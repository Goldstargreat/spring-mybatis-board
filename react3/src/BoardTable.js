function BoardTable({ rows, codes, onEdit, onRemove }) {
  // 타입 번호를 이름으로 바꾼다
  function codeName(code) {
    const found = codes.find((c) => c.code === code);
    return found ? found.name : code;
  }

  return (
    <table className="board-table">
      <thead>
        <tr>
          <th>번호</th>
          <th>타입</th>
          <th>제목</th>
          <th>작성자</th>
          <th>내용</th>
          <th>관리</th>
        </tr>
      </thead>
      <tbody>
        {rows.map((r) => (
          <tr key={r.num}>
            <td>{r.num}</td>
            <td>{codeName(r.codeType)}</td>
            <td>{r.title}</td>
            <td>{r.name}</td>
            <td>{r.content}</td>
            <td>
              <button onClick={() => onEdit(r)}>수정</button>
              <button className="danger" onClick={() => onRemove(r.num)}>삭제</button>
            </td>
          </tr>
        ))}
      </tbody>
    </table>
  );
}

export default BoardTable;