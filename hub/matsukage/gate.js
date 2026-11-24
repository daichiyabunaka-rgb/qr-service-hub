/* 松影別館ページ用アクセスゲート:
 * 未ログイン時はコンテンツを隠してログインフォームを表示、ログイン時は表示する。
 * cms-loader が保存HTMLを適用した後も window の 'cms:applied' イベントで再評価する。
 */
(function () {
  var OVERLAY_ID = 'matsukage-gate-overlay';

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
  var auth = firebase.auth();

  function wrap() { return document.querySelector('.wrap'); }
  function hideContent() { var w = wrap(); if (w) w.style.display = 'none'; }
  function showContent() { var w = wrap(); if (w) w.style.display = ''; }

  function buildOverlay() {
    var o = document.createElement('div');
    o.id = OVERLAY_ID;
    o.style.cssText = 'position:fixed;inset:0;background:#f4f4f4;display:flex;align-items:center;justify-content:center;z-index:9999;font-family:"Hiragino Sans","Hiragino Kaku Gothic ProN",Meiryo,sans-serif;';
    o.innerHTML =
      '<div style="background:#fff;border:1px solid #ccc;border-radius:10px;padding:24px;width:320px;box-shadow:0 2px 10px rgba(0,0,0,.15)">' +
      '  <b style="font-size:16px">松影　別館</b><br>' +
      '  <span style="font-size:12px;color:#666">このページの閲覧にはログインが必要です</span>' +
      '  <div style="margin-top:14px"><input type="text" id="gate-id" placeholder="ログインID（例: matsukage）" style="width:100%;box-sizing:border-box;padding:8px;border:1px solid #ccc;border-radius:6px;font-size:14px"></div>' +
      '  <div style="margin-top:8px"><input type="password" id="gate-pass" placeholder="パスワード" style="width:100%;box-sizing:border-box;padding:8px;border:1px solid #ccc;border-radius:6px;font-size:14px"></div>' +
      '  <button id="gate-login" style="margin-top:12px;width:100%;padding:9px;border:1px solid #1f1f2e;background:#1f1f2e;color:#fff;border-radius:6px;font-size:14px;cursor:pointer">ログイン</button>' +
      '  <div id="gate-status" style="margin-top:8px;font-size:12px;color:#c62828;min-height:16px"></div>' +
      '</div>';
    document.body.appendChild(o);

    document.getElementById('gate-login').addEventListener('click', function () {
      var rawId = document.getElementById('gate-id').value.trim();
      var email = rawId.indexOf('@') === -1 ? rawId + '@onetomanymyqrcode.web.app' : rawId;
      var password = document.getElementById('gate-pass').value;
      var st = document.getElementById('gate-status');
      st.textContent = 'ログイン中…';
      auth.signInWithEmailAndPassword(email, password)
        .catch(function (e) { st.textContent = 'ログイン失敗: ' + e.message; });
    });
  }

  function showGate() {
    hideContent();
    if (!document.getElementById(OVERLAY_ID)) buildOverlay();
  }

  function hideGate() {
    var o = document.getElementById(OVERLAY_ID);
    if (o) o.remove();
    showContent();
    // ログアウトボタン（右上固定）
    if (!document.getElementById('gate-logout')) {
      var b = document.createElement('button');
      b.id = 'gate-logout';
      b.textContent = 'ログアウト';
      b.style.cssText = 'position:fixed;top:8px;right:8px;z-index:9998;padding:4px 12px;font-size:12px;background:#fff;border:1px solid #999;border-radius:6px;cursor:pointer;font-family:inherit;';
      b.addEventListener('click', function () { auth.signOut(); });
      document.body.appendChild(b);
    }
  }

  function refresh(user) {
    if (user) hideGate(); else showGate();
  }

  // 最初にコンテンツを隠す（認証確認前のフラッシュ防止）
  hideContent();
  auth.onAuthStateChanged(refresh);
  // cms-loader が保存HTMLを適用した後も再評価（上書きでオーバーレイが消えないように）
  window.addEventListener('cms:applied', function () { refresh(auth.currentUser); });
  refresh(auth.currentUser);
})();
