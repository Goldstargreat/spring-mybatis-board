package ino.web.freeBoard.service;

import ino.web.freeBoard.dto.FreeBoardDto;

import java.util.List;
import java.util.Map;

import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

@Service
public class FreeBoardService {

	@Autowired
	private SqlSessionTemplate sqlSessionTemplate;

	/** 목록 + 검색. params: searchType, keyword, codeType, startDate, endDate */
	public List<FreeBoardDto> freeBoardList(Map<String, String> params){
		return sqlSessionTemplate.selectList("freeBoardGetList", params);
	}


	/** @return 실제로 저장된 행 수 (정상이면 1) */
	public int freeBoardInsertPro(FreeBoardDto dto){
		return sqlSessionTemplate.insert("freeBoardInsertPro", dto);
	}

	public FreeBoardDto getDetailByNum(int num){
		return sqlSessionTemplate.selectOne("freeBoardDetailByNum", num);
	}

	public int getNewNum(){
		return sqlSessionTemplate.selectOne("freeBoardNewNum");
	}

	/** @return 실제로 수정된 행 수 (0이면 이미 삭제된 글) */
	public int freeBoardModify(FreeBoardDto dto){
		return sqlSessionTemplate.update("freeBoardModify", dto);
	}

	/** @return 실제로 삭제된 행 수 (0이면 이미 삭제된 글) */
	public int FreeBoardDelete (int num) {
		return sqlSessionTemplate.delete("freeBoardDelete", num);
	}

	/**
	 * 다중삭제: for문 없이 목록을 통째로 넘겨 DELETE 한 번으로 처리
	 * @return 실제로 삭제된 행 수
	 */
	public int freeBoardMultiDelete(List<Integer> nums) {
		return sqlSessionTemplate.delete("freeBoardMultiDelete", nums);
	}

}
