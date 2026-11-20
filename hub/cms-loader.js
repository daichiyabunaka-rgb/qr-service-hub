/* CMS loader: Firestore sitePages/{page} に保存されたHTMLを公開ページへ適用する。
 * - 保存内容が全文HTML（<html>を含む）なら head/body を丸ごと置換し、自分自身を再注入して
 *   次回以降の保存も反映され続けるようにする
 * - 部分HTMLなら #page-body の中身だけを置換
 * - 管理画面(admin.html)は保存時にこのタグを取り除くのでループしない
 */
(function () {
  var tag = document.currentScript;
  var PAGE_ID = (tag && tag.getAttribute('data-page')) || 'home';

  if (!firebase.apps.length) {
    firebase.initializeApp({
      apiKey: "AIzaSyDvjhSZFpIQERYtwzh-dpy9zpxEdPoP9V8",
      authDomain: "onetomanymyqrcode.firebaseapp.com",
      projectId: "onetomanymyqrcode",
      storageBucket: "onetomanymyqrcode.firebasestorage.app",
      messagingSenderId: "296827022951",
      appId: "1:296827022951:web:b3611c2541471cde71aec2"
    });
  }
  var db = firebase.firestore();

  db.collection('sitePages').doc(PAGE_ID).get().then(function (doc) {
    if (!doc.exists) return;
    var d = doc.data();
    var html = d.bodyHtml || '';
    if (!html) return;

    if (/<html[\s>]/i.test(html)) {
      // 全文HTML → head/body ごと置換（innerHTML経由なので埋め込まれたscriptは実行されない）
      var nd = new DOMParser().parseFromString(html, 'text/html');
      if (nd.title) document.title = nd.title;
      document.head.innerHTML = nd.head.innerHTML;
      document.body.innerHTML = nd.body.innerHTML;
      // ローダーを再注入（このscriptはbodyごと消えているため）
      var s = document.createElement('script');
      s.src = '/cms-loader.js';
      s.setAttribute('data-page', PAGE_ID);
      document.body.appendChild(s);
    } else {
      // 部分HTML → #page-body の中身だけ置換
      var el = document.getElementById('page-body');
      if (el) el.innerHTML = html;
      if (d.title) document.title = d.title;
    }
  }).catch(function () { /* 静的HTMLのまま表示 */ });
})();
