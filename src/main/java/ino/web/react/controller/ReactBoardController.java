package ino.web.react.controller;

import ino.web.commonCode.service.CommCodeService;
import ino.web.freeBoard.dto.FreeBoardDto;
import ino.web.freeBoard.service.FreeBoardService;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestMethod;
import org.springframework.web.bind.annotation.ResponseBody;

/**
 * React 화면용 컨트롤러 (JSON 으로 주고받음)
 * 하는 일은 NexaTestController 와 같고, 넥사크로 XML 대신 JSON 을 쓴다.
 */
@Controller
public class ReactBoardController {

	@Autowired
	private FreeBoardService freeBoardService;   // 기존 게시판 서비스 재사용

	@Autowired
	private CommCodeService commCodeService;     // 공통코드 서비스 재사용

	private static final String BOARD_TYPE = "BOARD_TYPE";

	/**
	 * 조회: 공통코드 + 게시글 목록
	 * 응답: {"success":true, "codes":[{"code":"01","name":"자유"}...], "list":[{num, codeType, title, name, regdate, content}...]}
	 */
	@RequestMapping("/reactBoardList.ino")
	@ResponseBody
	public Map<String, Object> list() {
		Map<String, Object> result = new HashMap<String, Object>();
		try {
			// 1) 콤보용 공통코드 (사용 중인 것만)
			List<Map<String, String>> codes = new ArrayList<Map<String, String>>();
			for (HashMap<String, Object> c : commCodeService.selectCodeListByGroup(BOARD_TYPE)) {
				Map<String, String> code = new HashMap<String, String>();
				code.put("code", String.valueOf(c.get("CODE")));
				code.put("name", String.valueOf(c.get("CODE_NAME")));
				codes.add(code);
			}

			// 2) 이름→코드 표 ('사용 안 함' 코드 포함). 목록 SQL 이 '자유' 같은 이름을 주기 때문
			Map<String, String> nameToCode = new HashMap<String, String>();
			for (HashMap<String, Object> c : commCodeService.selectCommonCodeList()) {
				if (BOARD_TYPE.equals(String.valueOf(c.get("GR_CODE")))) {
					nameToCode.put(String.valueOf(c.get("CODE_NAME")), String.valueOf(c.get("CODE")));
				}
			}

			// 3) 게시글 목록 (타입은 코드로 바꿔서 보냄)
			List<FreeBoardDto> list = freeBoardService.freeBoardList(new HashMap<String, String>());
			for (FreeBoardDto dto : list) {
				String code = nameToCode.get(dto.getCodeType());
				if (code != null) dto.setCodeType(code);
			}

			result.put("success", true);
			result.put("codes", codes);
			result.put("list", list);   // DTO 리스트는 Jackson 이 JSON 배열로 바꿔줌
		} catch (Exception e) {
			e.printStackTrace();
			result.put("success", false);
			result.put("message", "조회 실패: " + e.getMessage());
		}
		return result;
	}

	/**
	 * 저장: 바뀐 줄만 받아서 처리
	 * 요청: {"inserted":[글...], "updated":[글...], "deleted":[번호...]}
	 * 응답: {"success":true/false, "message":"추가 N건, 수정 N건, 삭제 N건"}
	 */
	@SuppressWarnings("unchecked")
	@RequestMapping(value = "/reactBoardSave.ino", method = RequestMethod.POST)
	@ResponseBody
	public Map<String, Object> save(@RequestBody Map<String, Object> body) {
		Map<String, Object> result = new HashMap<String, Object>();
		int insertCnt = 0, updateCnt = 0, deleteCnt = 0;
		try {
			// 1) 삭제
			List<Object> deleted = (List<Object>) body.get("deleted");
			if (deleted != null) {
				for (Object num : deleted) {
					deleteCnt += freeBoardService.FreeBoardDelete(Integer.parseInt(String.valueOf(num)));
				}
			}

			// 2) 추가
			List<Map<String, Object>> inserted = (List<Map<String, Object>>) body.get("inserted");
			if (inserted != null) {
				for (Map<String, Object> row : inserted) {
					insertCnt += freeBoardService.freeBoardInsertPro(toDto(row));
				}
			}

			// 3) 수정
			List<Map<String, Object>> updated = (List<Map<String, Object>>) body.get("updated");
			if (updated != null) {
				for (Map<String, Object> row : updated) {
					FreeBoardDto dto = toDto(row);
					dto.setNum(Integer.parseInt(String.valueOf(row.get("num"))));
					updateCnt += freeBoardService.freeBoardModify(dto);
				}
			}

			result.put("success", true);
			result.put("message", "추가 " + insertCnt + "건, 수정 " + updateCnt + "건, 삭제 " + deleteCnt + "건");
		} catch (Exception e) {
			e.printStackTrace();
			result.put("success", false);
			result.put("message", "저장 실패: " + e.getMessage());
		}
		return result;
	}

	/** JSON 한 줄 → DTO (빈칸 검사 포함) */
	private FreeBoardDto toDto(Map<String, Object> row) throws Exception {
		FreeBoardDto dto = new FreeBoardDto();
		dto.setCodeType(str(row.get("codeType")));
		dto.setTitle(str(row.get("title")));
		dto.setName(str(row.get("name")));
		dto.setContent(str(row.get("content")));
		if (dto.getTitle().isEmpty() || dto.getName().isEmpty() || dto.getContent().isEmpty()) {
			throw new Exception("제목/작성자/내용은 비울 수 없어요.");
		}
		return dto;
	}

	private String str(Object o) {
		return o == null ? "" : String.valueOf(o).trim();
	}
}
