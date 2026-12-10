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

	<!-- 검색 : submit 대신 ajax로 보내므로 action 없음. 엔터로 submit 되는 것도 막는다 -->
	<form id="searchForm" onsubmit="return false;">
		<select name="searchType" id="searchType">
			<option value="all">전체</option>
			<option value="type">타입</option>
			<option value="num">번호</option>
			<option value="content">내용</option>
			<option value="title">제목</option>
			<option value="name">이름</option>
			<option value="date">기간</option>
		</select>

	<!-- 타입 검색용 -->
		<span class="searchBox" data-for="type">
			<select name="codeType" id="searchCodeType">
				<option value="01">자유</option>
				<option value="02">익명</option>
				<option value="03">QnA</option>
			</select>
		</span>

		<!-- 전체/번호/내용/제목/이름 검색용 -->
		<span class="searchBox" data-for="all num content title name">
			<input type="text" name="keyword" id="keyword" style="width: 150px;">
		</span>

		<!-- 기간 검색용 -->
		<span class="searchBox" data-for="date">
			<input type="date" name="startDate" id="startDate">
			~
			<input type="date" name="endDate" id="endDate">
		</span>

		<input type="button" value="검색" id="btnSearch">
		<span id="searchCount"></span>
	</form>

<!-- 	에러 메시지 (문구는 화면에서 정하고, 서버는 상태값과 실제 에러 내용만 넘겨준다) -->
	<c:if test="${not empty errorMessage}">
		<div style="color: red;">목록을 불러오는 중 오류가 발생했습니다. (${fn:escapeXml(errorMessage)})</div>
	</c:if>
	<div id="searchError" style="color: red;"></div>	<!-- ajax 검색 오류는 여기에 표시 -->
	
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
		showSearchBox();

		// 검색 버튼 / 검색어 칸에서 엔터
		$("#btnSearch").on("click", function() {
			search();
		});
		$("#keyword").on("keydown", function(e) {
			if (e.keyCode === 13) {
				search();
			}
		});

		// 검색 전 유효성검사 (문제가 있으면 alert 후 false)
		function checkSearch() {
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
			return true;
		}

		// ajax 검색: 페이지를 새로 그리지 않고 목록(tbody)만 바꾼다
		function search() {
			if (!checkSearch()) {
				return;
			}

			// 지금 보이는 검색칸 + 검색종류만 보낸다 (숨은 칸의 값이 섞이지 않도록)
			var data = $("#searchForm").find("select, input").filter(function() {
				var $box = $(this).closest(".searchBox");
				return $box.length === 0 || $box.is(":visible");
			}).serialize();

			$.ajax({
				url      : "./freeBoardSearch.ino",
				type     : "POST",
				data     : data,
				dataType : "json",
				success  : function(res) {
					// catch로 빠져도 응답은 success로 들어오므로 서버가 준 success 값으로 판단
					if (res.success) {
						$("#searchError").text("");
						drawList(res.list);
						$("#searchCount").text("검색 결과 " + res.count + "건");
					} else if (res.invalidNum) {
						$("#searchError").text("번호는 숫자만 입력할 수 있습니다.");
					} else {
						$("#searchError").text("검색 중 오류가 발생했습니다. (" + res.message + ")");
					}
				},
				error    : function(xhr) {
					alert("서버와 통신 중 오류가 발생했습니다. (상태코드 : " + xhr.status + ")");
				}
			});
		}

		// 받은 글 목록으로 표의 줄(tr)을 다시 만든다 (JSP의 c:forEach 와 같은 모양)
		// 글자는 .text() 로 넣어서 제목에 <태그>가 있어도 화면이 깨지지 않게 한다
		function drawList(list) {
			var $tb = $("#tb").empty();
			$("#chkAll").prop("checked", false);

			$.each(list, function(i, dto) {
				var $tr = $("<tr>");
				$tr.append($('<td style="width: 25px;" align="center">').append(
					$('<input type="checkbox" name="nums" class="chkRow">').val(dto.num)));
				$tr.append($('<td style="width: 55px; padding-left: 5px;" align="center">').text(dto.codeType));
				$tr.append($('<td style="width: 50px; padding-left: 10px;" align="center">').text(dto.num));
				$tr.append($('<td style="width: 125px;" align="center">').append(
					$("<a>").attr("href", "./freeBoardDetail.ino?num=" + dto.num).text(dto.title)));
				$tr.append($('<td style="width: 48px; padding-left: 50px;" align="center">').text(dto.name));
				$tr.append($('<td style="width: 100px; padding-left: 95px;" align="center">').text(dto.regdate));
				$tb.append($tr);
			});
		}

		// ===== 다중삭제 =====

		// 전체선택 체크박스 -> 모든 행 체크/해제
		$("#chkAll").on("click", function() {
			$(".chkRow").prop("checked", $(this).prop("checked"));
		});

		// 행 체크박스를 하나씩 바꿀 때 -> 전부 체크됐는지에 맞춰 전체선택 표시
		// (검색하면 줄이 새로 만들어지므로 tbody 에 걸어 두고 새 줄에도 동작하게 한다)
		$("#tb").on("click", ".chkRow", function() {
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
						$checked.closest("tr").remove();	// 지운 줄만 표에서 빼기 (검색 결과 화면은 그대로 유지)
						$("#chkAll").prop("checked", false);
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
