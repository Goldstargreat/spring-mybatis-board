// 서버에서 게시글 목록을 받아온다
export function loadList() {
    return fetch('/mavenBoard/reactBoardList.ino')
    .then((res) => res.json());
}

// 추가, 수정, 삭제할 글을 서버에 보낸다
export function saveBoard(body) {
    return fetch('/mavenBoard/reactBoardSave.ino', {
        method: 'POST',
        headers: {'Content-Type': 'application/json'},
        body: JSON.stringify(body)
    })
        .then((res) => res.json());
}