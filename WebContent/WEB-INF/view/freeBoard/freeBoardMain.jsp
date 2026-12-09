<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c"%>
<%@taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn"%>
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

	<!-- 검색 : 일반 GET submit (검색 결과 URL을 그대로 공유/새로고침 할 수 있도록) -->
	<form id="searchForm" action="./main.ino" method="get">
		<select name="searchType" id="searchType">
			<option value="all"     <c:if test="${param.searchType eq 'all'}">selected</c:if>>전체</option>
			<option value="type"    <c:if test="${param.searchType eq 'type'}">selected</c:if>>타입</option>
			<option value="num"     <c:if test="${param.searchType eq 'num'}">selected</c:if>>번호</option>
			<option value="content" <c:if test="${param.searchType eq 'content'}">selected</c:if>>내용</option>
			<option value="title"   <c:if test="${param.searchType eq 'title'}">selected</c:if>>제목</option>
			<option value="name"    <c:if test="${param.searchType eq 'name'}">selected</c:if>>이름</option>
			<option value="date"    <c:if test="${param.searchType eq 'date'}">selected</c:if>>기간</option>
		</select>

		<!-- 타입 검색용 -->
		<span class="searchBox" data-for="type">
			<select name="codeType" id="searchCodeType">
				<option value="01" <c:if test="${param.codeType eq '01'}">selected</c:if>>자유</option>
				<option value="02" <c:if test="${param.codeType eq '02'}">selected</c:if>>익명</option>
				<option value="03" <c:if test="${param.codeType eq '03'}">selected</c:if>>QnA</option>
			</select>
		</span>

		<!-- 번호/내용/제목/이름 검색용 -->
		<span class="searchBox" data-for="num content title name">
			<input type="text" name="keyword" id="keyword" value="${fn:escapeXml(param.keyword)}" style="width: 150px;">
		</span>

		<!-- 기간 검색용 -->
		<span class="searchBox" data-for="date">
			<input type="date" name="startDate" id="startDate" value="${fn:escapeXml(param.startDate)}">
			~
			<input type="date" name="endDate" id="endDate" value="${fn:escapeXml(param.endDate)}">
		</span>

		<input type="submit" value="검색">
	</form>

<!-- 	에러 메시지 (문구는 화면에서 정하고, 서버는 상태값과 실제 에러 내용만 넘겨준다) -->
	<c:if test="${invalidNum}">
		<div style="color: red;">번호는 숫자만 입력할 수 있습니다.</div>
	</c:if>
	<c:if test="${not empty errorMessage}">
		<div style="color: red;">검색 중 오류가 발생했습니다. (${fn:escapeXml(errorMessage)})</div>
	</c:if>
	
<!-- 	버튼과 목록 표 -->
	<div style="width:650px;" align="right">
		<a href="./freeBoardInsert.ino">글쓰기</a>
		&nbsp;
		<input type="button" value="삭제" id="btnMultiDelete">
	</div>
	<hr style="width: 600px;">
	<div style="padding-bottom: 10px;">
		<table border="1">
			<thead>
				<tr>
					<td style="width: 25px;" align="center"><input type="checkbox" id="chkAll" title="전체선택"></td>
					<td style="width: 55px; padding-left: 5px;" align="center">타입</td>
					<td style="width: 50px; padding-left: 10px;" align="center">글번호</td>
					<td style="width: 125px;" align="center">글제목</td>
					<td style="width: 48px; padding-left: 50px;" align="center">글쓴이</td>
					<td style="width: 100px; padding-left: 95px;" align="center">작성일시</td>
				</tr>
			</thead>
		</table>
	</div>
	<hr style="width: 600px;">

	<div>
		<table border="1">
			<tbody id="tb" name="tb">
					<c:forEach var="dto" items="${freeBoardList }">
						<tr>
							<td style="width: 25px;" align="center"><input type="checkbox" name="nums" class="chkRow" value="${dto.num }"></td>
							<td style="width: 55px; padding-left: 5px;" align="center">${dto.codeType }</td>
							<td style="width: 50px; padding-left: 10px;" align="center">${dto.num }</td>
							<td style="width: 125px;" align="center"><a href="./freeBoardDetail.ino?num=${dto.num }">${dto.title }</a></td>
							<td style="width: 48px; padding-left: 50px;" align="center">${dto.name }</td>
							<td style="width: 100px; padding-left: 95px;" align="center">${dto.regdate }</td>
						</tr>
					</c:forEach>
			</tbody>
		</table>
	</div>

<script type="text/javascript">
	$(function() {

		// ===== 검색 =====

		// 선택한 검색조건에 맞는 입력칸만 보여준다
		function showSearchBox() {
			var type = $("#searchType").val();
			$(".searchBox").each(function() {
				var targets = $(this).attr("data-for").split(" ");
				$(this).toggle($.inArray(type, targets) > -1);
			});
		}
		$("#searchType").on("change", function() {
			$("#keyword").val("");
			showSearchBox();
		});
		showSearchBox();	// 검색 후 돌아왔을 때도 맞는 칸이 보이도록

		// 검색 전 유효성검사
		$("#searchForm").on("submit", function() {
			var type    = $("#searchType").val();
			var keyword = $.trim($("#keyword").val());
			$("#keyword").val(keyword);

			if (type === "num" || type === "content" || type === "title" || type === "name") {
				if (keyword === "") {
					alert("검색어를 입력해주세요.");
					$("#keyword").focus();
					return false;
				}
				if (type === "num" && !/^\d+$/.test(keyword)) {
					alert("번호는 숫자만 입력할 수 있습니다.");
					$("#keyword").focus();
					return false;
				}
			}

			if (type === "date") {
				var start = $("#startDate").val();
				var end   = $("#endDate").val();
				if (start === "" && end === "") {
					alert("기간을 입력해주세요.");
					$("#startDate").focus();
					return false;
				}
				if (start !== "" && end !== "" && start > end) {	// YYYY-MM-DD 형식이라 문자열 비교로 날짜 비교가 된다
					alert("시작일이 종료일보다 늦을 수 없습니다.");
					$("#startDate").focus();
					return false;
				}
			}

			// 지금 조건에 안 쓰는 입력칸은 보내지 않는다 (주소창을 깔끔하게)
			$(".searchBox:hidden").find("input, select").prop("disabled", true);
			return true;
		});

		// ===== 다중삭제 =====

		// 전체선택 체크박스 -> 모든 행 체크/해제
		$("#chkAll").on("click", function() {
			$(".chkRow").prop("checked", $(this).prop("checked"));
		});

		// 행 체크박스를 하나씩 바꿀 때 -> 전부 체크됐는지에 맞춰 전체선택 표시
		$(".chkRow").on("click", function() {
			$("#chkAll").prop("checked", $(".chkRow").length === $(".chkRow:checked").length);
		});

		// 다중삭제
		$("#btnMultiDelete").on("click", function() {
			var $checked = $(".chkRow:checked");

			if ($checked.length === 0) {
				alert("삭제할 글을 선택해주세요.");
				return;
			}
			if (!confirm("선택한 " + $checked.length + "건을 삭제하시겠습니까?")) {
				return;
			}

			// 체크된 글번호를 배열로 모은다 -> [6, 7]
			var nums = $checked.map(function() {
				return $(this).val();
			}).get();

			$.ajax({
				url         : "./freeBoardMultiDelete.ino",
				type        : "POST",
				data        : { nums : nums },
				traditional : true,		// 배열을 nums=6&nums=7 형태로 보낸다 (기본값이면 nums[]=6 이 되어 서버가 못 받음)
				dataType    : "json",
				success     : function(res) {
					if (res.success) {
						alert(res.count + "건이 삭제되었습니다.");
						location.reload();
					} else {
						alert("삭제에 실패했습니다.\n사유 : " + (res.message ? res.message : "선택한 글이 존재하지 않습니다. (이미 삭제되었을 수 있습니다)"));
					}
				},
				error       : function(xhr) {
					alert("서버와 통신 중 오류가 발생했습니다. (상태코드 : " + xhr.status + ")");
				}
			});
		});
	});
</script>

</body>
</html>
