package ino.web.commonCode.service;

import java.util.HashMap;
import java.util.List;

import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

@Service
public class CommCodeService {

	@Autowired
	private SqlSessionTemplate sqlSessionTemplate;

	public List<HashMap<String, Object>> selectCommonCodeList() {
		return sqlSessionTemplate.selectList("selectCommonCodeList");
	}
	public List<HashMap<String, Object>> selectCommonGrCodeList() {
		return sqlSessionTemplate.selectList("selectCommonGrCodeList");
	}
	/** 그룹코드 하나의 코드 목록 (예: BOARD_TYPE → 01 자유, 02 익명, 03 QnA) */
	public List<HashMap<String, Object>> selectCodeListByGroup(String grCode) {
		return sqlSessionTemplate.selectList("selectCodeListByGroup", grCode);
	}
}
