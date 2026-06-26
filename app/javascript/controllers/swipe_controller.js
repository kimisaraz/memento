import { Controller } from "@hotwired/stimulus";

// 記事カードを左にスワイプ（ドラッグ）すると削除する Stimulus コントローラ。
//
// 役割分担がポイント:
//   - ジェスチャの検知・カードの動き  → この Stimulus が担当
//   - 実際の削除                      → 既存の Turbo 対応削除フォームを
//     requestSubmit() して Turbo Streams (destroy.turbo_stream.erb) に委ねる
//
// Pointer Events を使うので、スマホのタッチでも PC のマウスでも同じコードで動く。
export default class extends Controller {
  static targets = ["form"];
  static values = { threshold: { type: Number, default: 80 } };

  // これ以上動いたら「ドラッグ」とみなす（未満はタップ/クリック扱い）
  static DRAG_START = 8;

  connect() {
    this.startX = 0;
    this.armed = false;   // ポインタが押されている
    this.dragging = false; // ドラッグが確定した
  }

  // ポインタ押下: 位置を覚えるだけ。まだキャプチャしない
  // （ここでキャプチャすると削除ボタンの click が奪われてしまう）
  start(event) {
    if (event.button != null && event.button !== 0) return; // 主ボタン/タッチのみ
    this.startX = event.clientX;
    this.pointerId = event.pointerId;
    this.armed = true;
    this.dragging = false;
  }

  // 移動: 一定以上動いて初めてドラッグ開始。左方向だけ追従させる
  move(event) {
    if (!this.armed) return;
    const dx = event.clientX - this.startX;

    if (!this.dragging) {
      if (Math.abs(dx) < this.constructor.DRAG_START) return; // タップは妨げない
      this.dragging = true;
      this.element.style.transition = "none"; // 指追従中はアニメさせない
      this.element.setPointerCapture(this.pointerId);
    }

    const offset = Math.min(0, dx); // 左(負)のみ
    this.element.style.transform = `translateX(${offset}px)`;
    this.element.style.opacity = `${1 - Math.min(1, Math.abs(offset) / (this.thresholdValue * 2))}`;
  }

  // 離した: ドラッグしていなければ何もしない（click は削除ボタンへ届く）
  end(event) {
    if (!this.armed) return;
    this.armed = false;
    if (!this.dragging) return;

    this.dragging = false;
    this.element.style.transition = ""; // CSS 側の transition を復活

    if (event.clientX - this.startX < -this.thresholdValue) {
      this.confirmRemove();
    } else {
      this.reset();
    }
  }

  // 左へスライドアウトしつつ削除を実行（削除自体は Turbo Streams が担当）。
  // transitionend を待たず即送信するので、アニメの成否に関わらず確実に消える。
  confirmRemove() {
    this.element.style.transform = "translateX(-100%)";
    this.element.style.opacity = "0";
    this.formTarget.requestSubmit();
  }

  // 閾値に届かなかったので元の位置へ戻す
  reset() {
    this.element.style.transform = "";
    this.element.style.opacity = "";
  }
}
