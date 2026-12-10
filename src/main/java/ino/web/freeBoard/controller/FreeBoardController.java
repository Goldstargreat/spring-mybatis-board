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
	 * 메인 화면 (처음 들어올 때 전체 목록)
	 * 검색은 화면을 다시 그리지 않고 ajax(freeBoardSearch.ino)로 처리한다.
	 */
	@RequestMapping("/main.ino")
	public ModelAndView main(){
		ModelAndView mav = new ModelAndView();
		mav.setViewName("boardMain");

		try {
			List<FreeBoardDto> list = freeBoardService.freeBoardList(new HashMap<String, String>());	// 조건 없음 = 전체
			mav.addObject("freeBoardList", list);
		} catch (Exception e) {
			e.printStackTrace();
			mav.addObject("errorMessage", getErrorMessage(e));	// 실제 에러 원인만 (문구는 화면에서)
			mav.addObject("freeBoardList", new ArrayList<FreeBoardDto>());
		}
		return mav;
	}

	/**
	 * 검색 (ajax)
	 * 검색조건(searchType, keyword, codeType, startDate, endDate)을 받아 그대로 mapper에 넘긴다.
	 * (DTO는 수정 금지라 검색값은 Map으로 전달)
	 * 응답: {"success":성공여부, "invalidNum":번호형식오류, "count":검색건수, "list":[글목록], "message":에러내용(예외가 났을 때만)}
	 * 검색은 결과가 0건이어도 정상이므로, 성공 여부는 "검사 통과 + 예외 없음" 으로 판단한다.
	 */
	@RequestMapping(value = "/freeBoardSearch.ino", method = RequestMethod.POST)
	@ResponseBody
	public Map<String, Object> freeBoardSearch(@RequestParam Map<String, String> params){
		List<FreeBoardDto> list = new ArrayList<FreeBoardDto>();
		String errorMessage = null;

		// 번호 검색은 숫자만 허용 (문자가 들어가면 TO_NUMBER에서 DB 오류가 나므로 미리 막는다)
		boolean invalidNum = "num".equals(params.get("searchType"))
				&& !StringUtil.nullCheck(params.get("keyword")).matches("\\d+");

		if (!invalidNum) {
			try {
				list = freeBoardService.freeBoardList(params);
			} catch (Exception e) {
				e.printStackTrace();
				errorMessage = getErrorMessage(e);
			}
		}

		Map<String, Object> result = new HashMap<String, Object>();
		result.put("success", !invalidNum && errorMessage == null);
		result.put("invalidNum", invalidNum);
		result.put("count", list.size());
		result.put("list", list);
		result.put("message", errorMessage);
		return result;
	}

	@RequestMapping("/freeBoardInsert.ino")
	public String freeBoardInsert(){
		return "freeBoardInsert";
	}

	/**
	 * 글쓰기 (ajax)
	 * 성공/실패는 true/false를 직접 넣지 않고, DB가 돌려준 처리 건수(count)로만 판단한다.
	 * 응답: {"success":count>0, "count":건수, "num":새글번호, "message":에러내용(예외가 났을 때만)}
	 */
	@RequestMapping(value = "/freeBoardInsertPro.ino", method = RequestMethod.POST)
	@ResponseBody
	public Map<String, Object> freeBoardInsertPro(FreeBoardDto dto){
		int count = 0;			// 실제로 저장된 행 수 (저장을 못 하면 0 그대로)
		String errorMessage = null;

		// 서버 쪽 유효성검사 (화면 검사를 우회해서 들어오는 요청 대비). 빈 값이면 저장하지 않아 count = 0
		if (!isEmpty(dto.getName()) && !isEmpty(dto.getTitle()) && !isEmpty(dto.getContent())) {
			try {
				count = freeBoardService.freeBoardInsertPro(dto);
			} catch (Exception e) {
				e.printStackTrace();
				errorMessage = getErrorMessage(e);
			}
		}

		Map<String, Object> result = makeResult(count, errorMessage);
		result.put("num", dto.getNum());	// selectKey 덕분에 새 글번호가 들어 있음
		return result;
	}

	@RequestMapping("/freeBoardDetail.ino")
	public ModelAndView freeBoardDetail(@RequestParam("num") int num){
		FreeBoardDto dto = freeBoardService.getDetailByNum(num);
		return new ModelAndView("freeBoardDetail", "freeBoardDto", dto);
	}

	/**
	 * 글 수정 (ajax)
	 * 응답: {"success":count>0, "count":건수, "message":에러내용(예외가 났을 때만)}
	 */
	@RequestMapping(value = "/freeBoardModify.ino", method = RequestMethod.POST)
	@ResponseBody
	public Map<String, Object> freeBoardModify(FreeBoardDto dto){
		int count = 0;
		String errorMessage = null;

		if (!isEmpty(dto.getTitle()) && !isEmpty(dto.getContent())) {
			try {
				count = freeBoardService.freeBoardModify(dto);
			} catch (Exception e) {
				e.printStackTrace();
				errorMessage = getErrorMessage(e);
			}
		}
		return makeResult(count, errorMessage);
	}

	/**
	 * 다중삭제 (ajax)
	 * 요청: nums=6&nums=7  →  List<Integer> [6, 7]
	 * 응답: {"success":count>0, "count":삭제건수, "message":에러내용(예외가 났을 때만)}
	 */
	@RequestMapping(value = "/freeBoardMultiDelete.ino", method = RequestMethod.POST)
	@ResponseBody
	public Map<String, Object> freeBoardMultiDelete(@RequestParam(value = "nums", required = false) List<Integer> nums)
	{
		int count = 0;
		String errorMessage = null;

		if (nums != null && !nums.isEmpty()) {
			try {
				count = freeBoardService.freeBoardMultiDelete(nums);	// DB 접속은 여기서 1번
			} catch (Exception e) {
				e.printStackTrace();
				errorMessage = getErrorMessage(e);
			}
		}
		return makeResult(count, errorMessage);
	}

	/**
	 * 글 삭제 (ajax)
	 * 응답: {"success":count>0, "count":건수, "message":에러내용(예외가 났을 때만)}
	 */
	@RequestMapping(value = "/freeBoardDelete.ino", method = RequestMethod.POST)
	@ResponseBody
	public Map<String, Object> FreeBoardDelete(@RequestParam("num") int num){
		int count = 0;
		String errorMessage = null;

		try {
			count = freeBoardService.FreeBoardDelete(num);
		} catch (Exception e) {
			e.printStackTrace();
			errorMessage = getErrorMessage(e);
		}
		return makeResult(count, errorMessage);
	}

	// ===== 공통 =====

	/**
	 * ajax 응답 만들기.
	 * - success 에 true/false를 직접 쓰지 않는다. DB가 돌려준 처리 건수가 1 이상일 때만 성공이다.
	 *   (검사에서 걸렸거나 catch로 빠졌으면 DB를 못 다녀왔으므로 count는 0 → 자동으로 실패)
	 * - 안내 문구도 자바에서 만들지 않는다. 화면(JSP)이 success / count / message 를 보고 문구를 정한다.
	 *   message 에는 예외가 났을 때의 실제 에러 내용만 담긴다.
	 */
	private Map<String, Object> makeResult(int count, String errorMessage) {
		Map<String, Object> result = new HashMap<String, Object>();
		result.put("success", count > 0);
		result.put("count", count);
		result.put("message", errorMessage);
		return result;
	}

	/**
	 * 사용자에게 보여줄 에러 내용.
	 * MyBatis/Spring 예외는 메시지 안에 서버 파일 경로, SQL 전체가 들어 있어 길고 내부 정보가 노출된다.
	 * 그래서 예외를 감싼 껍데기를 벗겨 가장 안쪽의 진짜 원인(예: ORA-12899 ...) 한 줄만 돌려준다.
	 */
	private String getErrorMessage(Exception e) {
		Throwable root = e;
		while (root.getCause() != null && root.getCause() != root) {
			root = root.getCause();
		}
		// 메시지가 비어 있는 예외(NullPointerException 등)는 예외 이름이라도 보이도록
		return (root.getMessage() != null) ? root.getMessage().trim() : root.toString();
	}

	private boolean isEmpty(String value) {
		return StringUtil.nullCheck(value).trim().isEmpty();
	}
}
