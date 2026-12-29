import './App.css';
import { useEffect, useState } from "react";
import { loadList, saveBoard } from './api';
import BoardTable from './BoardTable';

function App() {
  const [title, setTitle] = useState('');
  const [name, setName] = useState('');
  const [content, setContent] = useState('');
  const [editing, setEditing] = useState(null);
  const [rows, setRows] = useState([]);
  const [codes, setCodes] = useState([]); // 타입 목록 기억하기 
  const [codeType, setCodeType] = useState('01');
  const [keyword, setKeyword] = useState('');

  // 처음 불러올 때 같이 저장하기 
  useEffect(() => {
    loadList()
      .then((data) => {
        setRows(data.list);
        setCodes(data.codes);
      })
      .catch(() => alert('게시글을 불러오지 못했습니다.'));
  }, []);

  function add() {
    // 1. 빈칸 검사
    if (title.trim() === '' || name.trim() === '' || content.trim() === '') {
      alert('제목, 작성자, 내용을 전부 입력하세요.');
      return;
    }
    // 2. 수정 중이면 updated, 아니면 inserted에 담는다
    const body = { inserted: [], updated: [], deleted: [] };
    if (editing) {
      body.updated = [{
        ...editing, codeType: codeType,
        title: title, content: content
      }];
    } else {
      body.inserted = [{
        codeType: codeType, title: title,
        name: name, content: content
      }];
    }

    // 3. 서버에 보내기   
    saveBoard(body)
      .then((data) => {
        // 4. 결과를 알리고 목록 다시 불러오기
        alert(data.message);
        if (!data.success) return;
        clear();
        return loadList().then((d) => setRows(d.list));
      })
      .catch((err) => {
        console.error(err);
        alert('저장하지 못했습니다: ' + err.message);
      });

  }
  function changeTitle(e) {
    setTitle(e.target.value);
  }
  function changeName(e) {
    setName(e.target.value);
  }
  // 새 글을 DB에 저장하기
  function changeContent(e) {
    setContent(e.target.value);
  }
  function changeCodeType(e) {
    setCodeType(e.target.value);
  }

  // 지우기: 입력칸을 모두 비우고 수정도 취소한다
  function clear() {
    setTitle('');
    setName('');
    setContent('');
    setEditing(null);
    setCodeType('01');
  }
  // 수정 시작: 고른 글을 입력칸에 채운다
  function startEdit(r) {
    setEditing(r);
    setTitle(r.title);
    setName(r.name);
    setContent(r.content);
    setCodeType(r.codeType);
  }

  // 삭제: 확인을 받고 DB에서 지운다
  function remove(num) {
    if (!window.confirm(num + '번 글을 삭제할까요?'))
      return;
    saveBoard({ inserted: [], updated: [], deleted: [num] })
      .then((data) => {
        alert(data.message);
        if (!data.success) return;
        return loadList().then((d) => setRows(d.list));
      })
      .catch((err) => {
        console.error(err);
        alert('삭제하지 못했습니다: ' + err.message);
      });
  }

  // 제목 작성자 내용 중 하나라도 검색어가 들어가 있는 글만 고른다.
  const shownRows = rows.filter((r) =>
    r.title.includes(keyword) ||
    r.name.includes(keyword) ||
    r.content.includes(keyword)
  );

  return (
    <div className='board'>
      <h2>내가 만든 react3</h2>

      <p>글 개수 : {shownRows.length}</p>
      <div className="form">
        <select value={codeType} onChange={changeCodeType}>
          {codes.map((c) => (
            <option key={c.code} value={c.code}>{c.name}</option>
          ))}
        </select>
        <input value={title} onChange={changeTitle} placeholder="제목" />
        <input value={name} onChange={changeName} placeholder="작성자" disabled={editing !== null} />
        <input className="wide" value={content} onChange={changeContent} placeholder="내용" />
        <button className="primary" onClick={add}>{editing ? '수정 저장' : '글쓰기'}</button>
        <button onClick={clear}>지우기</button>
      </div>
      {editing && <p>{editing.num}번 글 수정 중</p>}
      <p>
        검색: <input value={keyword} onChange={(e) =>
          setKeyword(e.target.value)} />
      </p>
      <BoardTable
        rows={shownRows}
        codes={codes}
        onEdit={startEdit}
        onRemove={remove}
      />
    </div>
  );
}

export default App;