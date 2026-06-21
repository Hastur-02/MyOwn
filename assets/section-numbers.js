/**
 * Adds hierarchical section numbers to headings:
 *   H2 → 第X章 标题
 *   H3 → X.Y 标题
 *   H4 → X.Y.Z 标题
 * Runs before TOC generation so the sidebar also shows numbers.
 */
(() => {
	const CN_NUM = [
		"零", "一", "二", "三", "四", "五",
		"六", "七", "八", "九", "十",
	];

	function toChineseNum(n) {
		if (n <= 10) return CN_NUM[n];
		if (n < 20) return "十" + CN_NUM[n % 10];
		if (n === 20) return "二十";
		if (n < 30) return "二十" + CN_NUM[n % 10];
		if (n === 30) return "三十";
		if (n < 40) return "三十" + CN_NUM[n % 10];
		return String(n);
	}

	function init() {
		const section = document.querySelector("article > section");
		if (!section) return;

		const headings = Array.from(
			section.querySelectorAll("h2, h3, h4"),
		).filter((h) => !h.closest('[role="doc-bibliography"]'));

		let ch = 0; // chapter counter (H2)
		let s = 0;  // section counter (H3)
		let ss = 0; // subsection counter (H4)

		headings.forEach((heading) => {
			// Skip if already numbered (avoid double-processing)
			if (heading.dataset.numbered) return;

			const tag = heading.tagName.toLowerCase();
			let prefix = "";

			if (tag === "h2") {
				ch += 1;
				s = 0;
				ss = 0;
				prefix = `第${toChineseNum(ch)}章 `;
			} else if (tag === "h3") {
				s += 1;
				ss = 0;
				prefix = `${ch}.${s} `;
			} else if (tag === "h4") {
				ss += 1;
				prefix = `${ch}.${s}.${ss} `;
			}

			// Prepend prefix as a styled span
			const span = document.createElement("span");
			span.className = "section-number";
			span.textContent = prefix;
			heading.insertBefore(span, heading.firstChild);
			heading.dataset.numbered = "true";
		});
	}

	if (document.readyState === "loading") {
		document.addEventListener("DOMContentLoaded", init);
	} else {
		init();
	}
})();
