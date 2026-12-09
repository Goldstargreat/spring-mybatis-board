package ino.web.freeBoard.controller;

import ino.web.freeBoard.common.util.StringUtil;
import ino.web.freeBoard.dto.FreeBoardDto;
import ino.web.freeBoard.service.FreeBoardService;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.servlet.ModelAndView;

@Controller
public class FreeBoardController 
{
	@Autowired
	private FreeBoardService freeBoardService;

	/**
	 * 목록 + 검색
	 * 검색조건(searchType, keyword, codeType, startDate, endDate)은 GET 파라미터로 받아 그대로 mapper에 넘긴다.
	 * (DTO는 수정 금지라 검색값은 Map으로 전달)
	 */
	@RequestMapping("/main.ino")
	public ModelAndView main(@RequestParam Map<String, String> params){
		ModelAndView mav = new ModelAndView();
		mav.setViewName("boardMain");

		// 번호 검색은 숫자만 허용 (문자가 들어가면 TO_NUMBER에서 DB 오류가 나므로 미리 막는다)
		if ("num".equals(params.get("searchType"))
				&& !StringUtil.nullCheck(params.get("keyword")).matches("\\d+")) {
			mav.addObject("errorMessage", "번호는 숫자만 입력할 수 있습니다.");
			mav.addObject("freeBoardList", new ArrayList<FreeBoardDto>());
			return mav;
		}

		try {
			List<FreeBoardDto> list = freeBoardService.freeBoardList(params);
			mav.addObject("freeBoardList", list);
		} catch (Exception e) {
			e.printStackTrace();
			mav.addObject("errorMessage", "검색 중 오류가 발생했습니다. (" + e.getMessage() + ")");
			mav.addObject("freeBoardList", new ArrayList<FreeBoardDto>());
		}
		return mav;
	}

	@RequestMapping("/freeBoardInsert.ino")
	public String freeBoardInsert(){
		return "freeBoardInsert";
	}

	/**
	 * 글쓰기 (ajax)
	 * 화면으로 이동하지 않고 JSON으로 결과만 돌려준다.
	 * 성공: {"success":true,  "num":새글번호}
	 * 실패: {"success":false, "message":실패사유}
	 */
	@RequestMapping(value = "/freeBoardInsertPro.ino", method = RequestMethod.POST)
	@ResponseBody
	public Map<String, Object> freeBoardInsertPro(FreeBoardDto dto){
		Map<String, Object> result = new HashMap<String, Object>();

		// 서버 쪽 유효성검사 (화면 검사를 우회해서 들어오는 요청 대비)
		if (StringUtil.nullCheck(dto.getName()).isEmpty()
				|| StringUtil.nullCheck(dto.getTitle()).isEmpty()
				|| StringUtil.nullCheck(dto.getContent()).isEmpty()) {
			result.put("success", false);
			result.put("message", "이름, 제목, 내용은 필수 입력입니다.");
			return result;
		}

		try {
			freeBoardService.freeBoardInsertPro(dto);
			result.put("success", true);
			result.put("num", dto.getNum());
		} catch (Exception e) {
			e.printStackTrace();
			result.put("success", false);
			result.put("message", e.getMessage());
		}
		return result;
	}

	@RequestMapping("/freeBoardDetail.ino")
	public ModelAndView freeBoardDetail(@RequestParam("num") int num){
		FreeBoardDto dto = freeBoardService.getDetailByNum(num);
		return new ModelAndView("freeBoardDetail", "freeBoardDto", dto);
	}

	/**
	 * 글 수정 (ajax)
	 * 성공: {"success":true} / 실패: {"success":false, "message":실패사유}
	 */
	@RequestMapping(value = "/freeBoardModify.ino", method = RequestMethod.POST)
	@ResponseBody
	public Map<String, Object> freeBoardModify(FreeBoardDto dto){
		Map<String, Object> result = new HashMap<String, Object>();

		if (StringUtil.nullCheck(dto.getTitle()).isEmpty()
				|| StringUtil.nullCheck(dto.getContent()).isEmpty()) {
			result.put("success", false);
			result.put("message", "제목, 내용은 필수 입력입니다.");
			return result;
		}

		try {
			int count = freeBoardService.freeBoardModify(dto);
			result.put("success", count > 0);
			if (count == 0) {
				result.put("message", "해당 글이 존재하지 않습니다. (이미 삭제되었을 수 있습니다)");
			}
		} catch (Exception e) {
			e.printStackTrace();
			result.put("success", false);
			result.put("message", e.getMessage());
		}
		return result;
	}

	/**
	 * 다중삭제 (ajax)
	 * 요청: nums=6&nums=7  →  List<Integer> [6, 7]
	 * 성공: {"success":true, "count":삭제건수} / 실패: {"success":false, "message":실패사유}
	 */
	@RequestMapping(value = "/freeBoardMultiDelete.ino", method = RequestMethod.POST)
	@ResponseBody
	public Map<String, Object> freeBoardMultiDelete(@RequestParam(value = "nums", required = false) List<Integer> nums)
	{
		Map<String, Object> result = new HashMap<String, Object>();

		if (nums == null || nums.isEmpty()) {
			result.put("success", false);
			result.put("message", "삭제할 글을 선택해주세요.");
			return result;
		}

		try {
			int count = freeBoardService.freeBoardMultiDelete(nums);	// DB 접속은 여기서 1번
			result.put("success", count > 0);
			result.put("count", count);
			if (count == 0) 
			{
				result.put("message", "선택한 글이 존재하지 않습니다. (이미 삭제되었을 수 있습니다)");
			}
		} catch (Exception e) {
			e.printStackTrace();
			result.put("success", false);
			result.put("message", e.getMessage());
		}
		return result;
	}

	/**
	 * 글 삭제 (ajax)
	 * 성공: {"success":true} / 실패: {"success":false, "message":실패사유}
	 */
	@RequestMapping(value = "/freeBoardDelete.ino", method = RequestMethod.POST)
	@ResponseBody
	public Map<String, Object> FreeBoardDelete(@RequestParam("num") int num){
		Map<String, Object> result = new HashMap<String, Object>();

		try {
			int count = freeBoardService.FreeBoardDelete(num);
			result.put("success", count > 0);
			if (count == 0) {
				result.put("message", "해당 글이 존재하지 않습니다. (이미 삭제되었을 수 있습니다)");
			}
		} catch (Exception e) {
			e.printStackTrace();
			result.put("success", false);
			result.put("message", e.getMessage());
		}
		return result;
	}
}