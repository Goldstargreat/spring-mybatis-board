<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c"%>
<!DOCTYPE html PUBLIC "-//W3C//DTD HTML 4.01 Transitional//EN" "http://www.w3.org/TR/html4/loose.dtd">
<html>
<head>
<meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
<title>Insert title here</title>
</head>
<body>
<!-- 	게시판 제목과 목록 이동 -->
	<div>
		<h1>자유게시판</h1>
	</div>
	<div style="width:650px;" align="right">
		<a href="./main.ino">리스트로</a>
	</div>
	<hr style="width: 600px">
	
<!-- 	form 선언  -->
	<form id="detailForm" name="detailForm" onsubmit="return false;">
		<input type="hidden" name="num" id="num" value="${freeBoardDto.num }" />
		<table border="1">
			<tbody>
				<tr>
					<td style="width: 150px;" align="center">타입 :</td>
					<td style="width: 400px;">
<!-- 						게시글 타입 선택  -->
						<select name="codeType" id="codeType">
							<option value="01" <c:if test="${freeBoardDto.codeType eq '01'}">selected</c:if>>자유</option>
							<option value="02" <c:if test="${freeBoardDto.codeType eq '02'}">selected</c:if>>익명</option>
							<option value="03" <c:if test="${freeBoardDto.codeType eq '03'}">selected</c:if>>QnA</option>
						</select>
					</td>
				</tr>
				<tr>
<!-- 					작성자 이름  -->
					<td style="width: 150px;"align="center">이름 :</td>
					<td style="width: 400px;"><input type="text" name="name" value="${freeBoardDto.name }" readonly/></td>
				</tr>
				<tr>
<!-- 				게시글 제목 -->
					<td style="width: 150px;"align="center">제목 :</td>
					<td style="width: 400px;"><input type="text" name="title" id="title" value="${freeBoardDto.title }"/></td>
				</tr>
				<tr>
					<td style="width: 150px;"align="center">내용 :</td>
					<td style="width: 400px;"><textarea name="content" id="content" rows="25" cols="65"  >${freeBoardDto.content }</textarea></td>
				</tr>
			</tbody>
			<tfoot>
				<tr>
					<td></td>
					<td align="right">
					<input type="button" value="수정" id="btnModify">
					<input type="button" value="삭제" id="btnDelete">
					<input type="button" value="취소" onclick="location.href='./main.ino'">
					&nbsp;&nbsp;&nbsp;
					</td>
				</tr>
			</tfoot>
		</table>

	</form>

<!-- 자바스크립트 시작 부분  -->
<script type="text/javascript">
	$(function() {

		// 수정
		$("#btnModify").on("click", function() {
			if (!checkForm()) {
				return;
			}
			if (!confirm("글을 수정하시겠습니까?")) {
				return;
			}
	
			// 아작스 통신 
			$.ajax({
				url      : "./freeBoardModify.ino",
				type     : "POST",
				data     : $("#detailForm").serialize(),
				dataType : "json",
				success  : function(res) {
					if (res.success) {
						if (confirm("수정되었습니다.\nmain으로 돌아가시겠습니까?")) {
							location.href = "./main.ino";
						} else {
							location.reload();	// 수정된 내용으로 다시 보기
						}
					} else {
						alert("수정에 실패했습니다.\n사유 : " + (res.message ? res.message : "해당 글이 없거나 제목/내용이 비어 있습니다."));
					}
				},
				error    : function(xhr) {
					alert("서버와 통신 중 오류가 발생했습니다. (상태코드 : " + xhr.status + ")");
				}
			});
		});

		// 삭제
		$("#btnDelete").on("click", function() {
			if (!confirm("글을 삭제하시겠습니까?")) {
				return;
			}

			$.ajax({
				url      : "./freeBoardDelete.ino",
				type     : "POST",
				data     : { num : $("#num").val() },
				dataType : "json",
				success  : function(res) {
					if (res.success) {
						alert("삭제되었습니다.");
						location.href = "./main.ino";	// 지운 글의 상세화면에는 머무를 수 없으므로 main으로
					} else {
						alert("삭제에 실패했습니다.\n사유 : " + (res.message ? res.message : "해당 글이 존재하지 않습니다. (이미 삭제되었을 수 있습니다)"));
					}
				},
				error    : function(xhr) {
					alert("서버와 통신 중 오류가 발생했습니다. (상태코드 : " + xhr.status + ")");
				}
			});
		});
	});

	// 제목/내용 중 빈 값이 있으면 false (이름은 수정 불가라 검사하지 않음)
	function checkForm() {
		var fields = [
			{ id : "title",   label : "제목" },
			{ id : "content", label : "내용" }
		];

		for (var i = 0; i < fields.length; i++) {
			var $el = $("#" + fields[i].id);
			if ($.trim($el.val()) === "") {
				alert(fields[i].label + "을(를) 입력해주세요.");
				$el.focus();
				return false;
			}
		}
		return true;
	}
</script>

</body>
</html>