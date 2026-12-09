<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<!DOCTYPE html PUBLIC "-//W3C//DTD HTML 4.01 Transitional//EN" "http://www.w3.org/TR/html4/loose.dtd">
<html>
<head>
<meta http-equiv="Content-Type" content="text/html; charset=UTF-8">
<title>Insert title here</title>
</head>
<body>
	<div>
		<h1>자유게시판</h1>
	</div>
	<div style="width:650px;" align="right">
		<a href="./main.ino">리스트로</a>
	</div>
	<hr style="width: 600px">

	<!-- submit 대신 ajax로 보내므로 action 없음. 엔터로 submit 되는 것도 막는다 -->
	<form id="insertForm" name="insertForm" onsubmit="return false;">

		<table border="1">
			<tbody>
				<tr>
					<td style="width: 150px;" align="center">타입 :</td>
					<td style="width: 400px;">
						<select name="codeType" id="codeType">
							<option value="01">자유</option>
							<option value="02">익명</option>
							<option value="03">QnA</option>
						</select>
					</td>
				</tr>
				<tr>
					<td style="width: 150px;"align="center">이름 :</td>
					<td style="width: 400px;"><input type="text" name="name" id="name"/></td>
				</tr>
				<tr>
					<td style="width: 150px;"align="center">제목 :</td>
					<td style="width: 400px;"><input type="text" name="title" id="title"/></td>
				</tr>
				<tr>
					<td style="width: 150px;"align="center">내용 :</td>
					<td style="width: 400px;"><textarea name="content" id="content" rows="25" cols="65" ></textarea></td>
				</tr>
			</tbody>
			<tfoot>
				<tr>
					<td></td>
					<td align="right">
					<input type="button" value="글쓰기" id="btnInsert">
					<input type="button" value="다시쓰기" onclick="this.form.reset()">
					<input type="button" value="취소" onclick="location.href='./main.ino'">
					&nbsp;&nbsp;&nbsp;
					</td>
				</tr>
			</tfoot>
		</table>

	</form>

<script type="text/javascript">
	$(function() {
		$("#btnInsert").on("click", function() {

			// 1) 유효성검사: 빈 값이 있으면 alert 후 머무르기
			if (!checkForm()) {
				return;
			}

			// 2) 등록 확인: 취소를 누르면 머무르기
			if (!confirm("글을 등록하시겠습니까?")) {
				return;
			}

			// 3) ajax로 저장 요청 (보내고, 결과 JSON을 받는다)
			$.ajax({
				url      : "./freeBoardInsertPro.ino",
				type     : "POST",
				data     : $("#insertForm").serialize(),
				dataType : "json",
				success  : function(res) {
					// catch로 빠져도 응답은 success로 들어오므로 서버가 준 success 값으로 판단한다
					if (res.success) {
						if (confirm("등록되었습니다.\nmain으로 돌아가시겠습니까?")) {
							location.href = "./main.ino";
						} else {
							location.href = "./freeBoardDetail.ino?num=" + res.num;
						}
					} else {
						alert("등록에 실패했습니다.\n사유 : " + (res.message ? res.message : "이름, 제목, 내용은 필수 입력입니다."));
					}
				},
				error    : function(xhr) {
					// 서버가 응답을 못 준 경우 (404, 500, 서버 꺼짐 등)
					alert("서버와 통신 중 오류가 발생했습니다. (상태코드 : " + xhr.status + ")");
				}
			});
		});
	});

	// 이름/제목/내용 중 빈 값이 있으면 false
	function checkForm() {
		var fields = [
			{ id : "name",    label : "이름" },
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
