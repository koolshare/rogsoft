<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head>
<meta http-equiv="X-UA-Compatible" content="IE=Edge"/>
<meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
<meta HTTP-EQUIV="Pragma" CONTENT="no-cache"/>
<meta HTTP-EQUIV="Expires" CONTENT="-1"/>
<link rel="shortcut icon" href="images/favicon.png"/>
<link rel="icon" href="images/favicon.png"/>
<title>软件中心 - Tailscale</title>
<link rel="stylesheet" type="text/css" href="index_style.css" />
<link rel="stylesheet" type="text/css" href="form_style.css" />
<link rel="stylesheet" type="text/css" href="usp_style.css" />
<link rel="stylesheet" type="text/css" href="css/element.css" />
<link rel="stylesheet" type="text/css" href="/res/softcenter.css" />
<script type="text/javascript" src="/js/jquery.js"></script>
<script type="text/javascript" src="/state.js"></script>
<script type="text/javascript" src="/general.js"></script>
<script type="text/javascript" src="/popup.js"></script>
<script type="text/javascript" src="/validator.js"></script>
<script type="text/javascript" src="/res/softcenter.js"></script>
<script type="text/javascript" src="/help.js"></script>
<style type="text/css">
/* ==================== Theme Variables (Aligned with Module_frpc.asp, SDN.asp & softcenter.css) ==================== */
/* Default: ASUSWRT (RT-BE88U / Merlin dark slate) */
#app {
	--ts-radius: 8px;
	--ts-radius-sm: 5px;
	--ts-radius-pill: 999px;
	--ts-panel-bg: transparent;
	--ts-accent: #4cb5ff;
	--ts-accent-strong: #1b6f8a;
	--ts-accent-secondary: #4cb5ff;
	--ts-accent-soft: rgba(37, 128, 232, 0.18);
	--ts-accent-border: rgba(76, 181, 255, 0.45);
	--ts-link: #86d0ff;
	--ts-btn-bg: #1b6f8a;
	--ts-btn-border: #2992b3;
	--ts-btn-hover: #2383a1;
	--ts-btn-text: #ffffff;
	--ts-switch-on: #1f8ab0;
	--ts-surface: rgba(0, 0, 0, 0.22);
	--ts-surface-alt: rgba(0, 0, 0, 0.28);
	--ts-border: rgba(255, 255, 255, 0.14);
	--ts-text: #f0f4f8;
	--ts-muted: #c5d3da;
	--ts-input-bg: rgba(15, 22, 26, 0.68);
	--ts-input-border: rgba(255, 255, 255, 0.2);
	--ts-input-text: #f8fafc;
	--ts-code-bg: #14191d;
	--ts-code-text: #d6e4ee;
	--ts-ok: #77e7a9;
	--ts-ok-soft: rgba(34, 197, 94, 0.16);
	--ts-warn: #ffd38a;
	--ts-warn-soft: rgba(240, 173, 78, 0.15);
	--ts-err: #ef4444;
	--ts-err-soft: rgba(239, 68, 68, 0.16);
	--ts-shadow: 0 2px 10px rgba(0, 0, 0, 0.18);
	--ts-modal-bg: #263238;
	--ts-ip-color: #96dcff;
	--ts-subtext: #b7c6cf;
	--ts-tool-fill: #92d6ff;
	--ts-tool-ink: #0d2a3a;
	--ts-hero-bg: #20333f;
	--ts-halo: 77,189,255;
	--ts-switch-track: #225c71;
	--ts-switch-edge: #63b4d4;
	--ts-switch-knob: #a8ddf6;
}

/* ROG Theme (Aligned with sdn_ROG.css: neutral graphite + sharp HUD corners + #FF3535 / #0A5EDB->#DB0A2C) */
#app[skin="ROG"] {
	--ts-radius: 0px;
	--ts-radius-sm: 2px;
	--ts-radius-pill: 2px;
	--ts-panel-bg: rgba(18, 18, 22, 0.90);
	--ts-accent: #ff3535;
	--ts-accent-strong: #cf0a2c;
	--ts-accent-secondary: #00d68f;
	--ts-accent-soft: rgba(255, 53, 53, 0.12);
	--ts-accent-border: rgba(255, 53, 53, 0.48);
	--ts-link: #ff959f;
	--ts-btn-bg: #9e1b24;
	--ts-btn-border: #cf2a36;
	--ts-btn-hover: #b9202b;
	--ts-btn-text: #ffffff;
	--ts-switch-on: #cf0a2c;
	--ts-surface: rgba(255, 255, 255, 0.06);
	--ts-surface-alt: rgba(0, 0, 0, 0.36);
	--ts-border: rgba(255, 255, 255, 0.12);
	--ts-text: #f2f2f2;
	--ts-muted: #c1c1c9;
	--ts-input-bg: rgba(12, 12, 15, 0.85);
	--ts-input-border: rgba(255, 255, 255, 0.18);
	--ts-input-text: #ffffff;
	--ts-code-bg: #111114;
	--ts-code-text: #ebebeb;
	--ts-ok: #52dfae;
	--ts-ok-soft: rgba(0, 214, 143, 0.15);
	--ts-shadow: 0 2px 12px rgba(0, 0, 0, 0.35);
	--ts-modal-bg: #18181c;
	--ts-ip-color: #fff0ed;
	--ts-subtext: #a1a2ae;
	--ts-tool-fill: #bd2335;
	--ts-tool-ink: #fff;
	--ts-hero-bg: #19181e;
	--ts-halo: 255,62,78;
	--ts-switch-track: #592530;
	--ts-switch-edge: #b5505d;
	--ts-switch-knob: #ffbfc3;
}

/* TS 天选 Theme (Aligned with TX-AX6000 difference.css & softcenter.css: obsidian glass + #2ED9C3 mint-teal) */
#app[skin="TS"],
#app[skin="TX"] {
	--ts-radius: 4px;
	--ts-radius-sm: 3px;
	--ts-radius-pill: 999px;
	--ts-panel-bg: rgba(11, 17, 20, 0.91);
	--ts-accent: #2ed9c3;
	--ts-accent-strong: #158f80;
	--ts-accent-secondary: #27eed5;
	--ts-accent-soft: rgba(46, 217, 195, 0.14);
	--ts-accent-border: rgba(46, 217, 195, 0.45);
	--ts-link: #62e4d5;
	--ts-btn-bg: #158f80;
	--ts-btn-border: #2ed9c3;
	--ts-btn-hover: #1ba897;
	--ts-btn-text: #ffffff;
	--ts-switch-on: #2ed9c3;
	--ts-surface: rgba(0, 0, 0, 0.32);
	--ts-surface-alt: rgba(0, 0, 0, 0.44);
	--ts-border: rgba(46, 217, 195, 0.24);
	--ts-text: #eef6f7;
	--ts-muted: #b0c7ca;
	--ts-input-bg: rgba(10, 14, 18, 0.82);
	--ts-input-border: rgba(46, 217, 195, 0.30);
	--ts-input-text: #f5fbfb;
	--ts-code-bg: #0c1115;
	--ts-code-text: #e0f5f2;
	--ts-ok: #56e4b4;
	--ts-ok-soft: rgba(46, 217, 195, 0.16);
	--ts-shadow: 0 2px 12px rgba(0, 0, 0, 0.30);
	--ts-modal-bg: #131a20;
	--ts-ip-color: #72efdd;
	--ts-subtext: #9aafaf;
	--ts-tool-fill: #5fe3ce;
	--ts-tool-ink: #092e2a;
	--ts-hero-bg: #0f2022;
	--ts-halo: 48,219,198;
	--ts-switch-track: #134e4a;
	--ts-switch-edge: #3c9488;
	--ts-switch-knob: #8feade;
}

/* TUF Theme (Aligned with sdn_TUF.css: tactical carbon #1C1C1D + #FF9E1B orange-gold + #00D5FF tech highlight) */
#app[skin="TUF"] {
	--ts-radius: 0px;
	--ts-radius-sm: 2px;
	--ts-radius-pill: 2px;
	--ts-panel-bg: rgba(22, 22, 24, 0.92);
	--ts-accent: #ff9e1b;
	--ts-accent-strong: #d0982c;
	--ts-accent-secondary: #00d5ff;
	--ts-accent-soft: rgba(255, 158, 27, 0.14);
	--ts-accent-border: rgba(255, 158, 27, 0.50);
	--ts-link: #ffbf64;
	--ts-btn-bg: #a87616;
	--ts-btn-border: #ff9e1b;
	--ts-btn-hover: #be861b;
	--ts-btn-text: #ffffff;
	--ts-switch-on: #ff9e1b;
	--ts-surface: rgba(84, 86, 90, 0.22);
	--ts-surface-alt: rgba(28, 28, 29, 0.86);
	--ts-border: rgba(255, 255, 255, 0.12);
	--ts-text: #ebebeb;
	--ts-muted: #c6c6cb;
	--ts-input-bg: rgba(18, 18, 20, 0.90);
	--ts-input-border: rgba(255, 255, 255, 0.18);
	--ts-input-text: #ffffff;
	--ts-code-bg: #141416;
	--ts-code-text: #ebebeb;
	--ts-ok: #6edfc2;
	--ts-ok-soft: rgba(0, 213, 255, 0.14);
	--ts-shadow: 0 2px 12px rgba(0, 0, 0, 0.36);
	--ts-modal-bg: #1c1c1d;
	--ts-ip-color: #ffcf88;
	--ts-subtext: #aaa9ad;
	--ts-tool-fill: #ffc265;
	--ts-tool-ink: #271c0c;
	--ts-hero-bg: #1a1918;
	--ts-halo: 255,165,58;
	--ts-switch-track: #594121;
	--ts-switch-edge: #a88147;
	--ts-switch-knob: #ffd08a;
}

/* UI4 Light Theme (Aligned with sdn_WHITE.css) */
#app.ts-ui-light {
	--ts-panel-bg: transparent;
	--ts-accent: #006ce1;
	--ts-accent-strong: #0058b8;
	--ts-accent-secondary: #006ce1;
	--ts-accent-soft: rgba(0, 108, 225, 0.10);
	--ts-accent-border: rgba(0, 108, 225, 0.36);
	--ts-link: #0757a6;
	--ts-btn-bg: #006ce1;
	--ts-btn-border: #0058b8;
	--ts-btn-hover: #0058b8;
	--ts-btn-text: #ffffff;
	--ts-switch-on: #006ce1;
	--ts-surface: rgba(255, 255, 255, 0.96);
	--ts-surface-alt: #f5f7fa;
	--ts-border: #dcdcdc;
	--ts-text: #1e293b;
	--ts-muted: #526273;
	--ts-input-bg: #ffffff;
	--ts-input-border: #cbd5e1;
	--ts-input-text: #0f172a;
	--ts-code-bg: #f8fafc;
	--ts-code-text: #0f172a;
	--ts-ok: #137344;
	--ts-ok-soft: rgba(22, 163, 74, 0.12);
	--ts-shadow: 0 2px 10px rgba(15, 23, 42, 0.06);
	--ts-modal-bg: #ffffff;
	--ts-ip-color: #0757a6;
	--ts-subtext: #526273;
	--ts-tool-fill: #0062ca;
	--ts-tool-ink: #fff;
	--ts-hero-bg: #fbfdff;
	--ts-halo: 0,108,225;
	--ts-switch-track: #246aa6;
	--ts-switch-edge: #1261a5;
	--ts-switch-knob: #fff;
}

/* Outer FormTitle & page background fallback per skin */
#app[skin="ROG"] {
	background-color: #0b070e;
}

#app[skin="TUF"] {
	background-color: #0e0e10;
}

#app[skin="TS"],
#app[skin="TX"] {
	background-color: #060c10;
}

#app[skin="ROG"] #FormTitle > tbody > tr > td,
#app[skin="ROG"] #FormTitle > tr > td {
	background: var(--ts-panel-bg) !important;
	border: 1px solid rgba(255, 255, 255, 0.08);
}

#app[skin="TUF"] #FormTitle > tbody > tr > td,
#app[skin="TUF"] #FormTitle > tr > td {
	background: var(--ts-panel-bg) !important;
	border: 1px solid rgba(255, 158, 27, 0.22);
}

#app[skin="TS"] #FormTitle > tbody > tr > td,
#app[skin="TS"] #FormTitle > tr > td,
#app[skin="TX"] #FormTitle > tbody > tr > td,
#app[skin="TX"] #FormTitle > tr > td {
	background: var(--ts-panel-bg) !important;
	border: 1px solid rgba(46, 217, 195, 0.24);
}

/* ==================== Scoped Base ==================== */
.ts-wrap,
.ts-wrap *,
.ts-modal-mask,
.ts-modal-mask *,
.ts-route-tip {
	box-sizing: border-box;
}

.ts-wrap {
	padding: 14px 16px 18px;
	color: var(--ts-text);
	font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", "PingFang SC", "Microsoft YaHei", sans-serif;
	font-size: 13px;
	line-height: 1.5;
	text-align: left;
}

.ts-wrap b,
.ts-wrap strong {
	color: var(--ts-text);
	font-weight: 600;
}

.ts-wrap code {
	color: var(--ts-text);
	font: 12px Consolas, monospace;
}

.ts-help-content code {
	background: var(--ts-surface-alt);
	color: var(--ts-link);
	padding: 1px 5px;
	border-radius: 4px;
	font-family: "JetBrains Mono", Consolas, "Lucida Console", monospace;
	font-size: 11.5px;
}

.ts-hidden {
	display: none !important;
}

/* ==================== Header ==================== */
.ts-header {
	display: flex;
	align-items: center;
	justify-content: space-between;
	gap: 12px;
	padding-bottom: 12px;
}

.ts-title-group {
	display: flex;
	flex-direction: column;
	align-items: flex-start;
	gap: 7px;
}

.ts-title {
	font-size: 19px;
	font-weight: 700;
	letter-spacing: 0.2px;
	line-height: 1.2;
	color: var(--ts-text);
}

.ts-meta-row {
	display: flex;
	align-items: center;
	flex-wrap: wrap;
	gap: 0;
}

.ts-meta-row .ts-badge {
	background: transparent !important;
	color: var(--ts-subtext) !important;
	border: none;
	border-radius: 0;
	padding: 0;
	font-size: 11.5px;
	font-weight: 500;
	line-height: 14px;
}

.ts-meta-row .ts-badge + .ts-badge {
	margin-left: 9px;
	padding-left: 9px;
	border-left: 1px solid var(--ts-border);
}

.ts-badge {
	display: inline-flex;
	align-items: center;
	padding: 2px 8px;
	border-radius: var(--ts-radius-pill);
	font-size: 11px;
	font-weight: 600;
	border: 1px solid var(--ts-accent-border);
	background: var(--ts-accent-soft) !important;
	color: var(--ts-accent) !important;
	white-space: nowrap;
}

.ts-badge-neutral {
	border-color: var(--ts-border);
	background: var(--ts-surface-alt) !important;
	color: var(--ts-muted) !important;
}

.ts-meta-row .ts-badge-link,
.ts-notice-cta {
	color: var(--ts-link) !important;
	text-decoration: none;
}

.ts-meta-row .ts-badge-link:hover,
.ts-notice-cta:hover {
	text-decoration: underline;
}

.ts-badge-ok {
	border-color: rgba(34, 197, 94, 0.45);
	background: var(--ts-ok-soft) !important;
	color: var(--ts-ok) !important;
}

.ts-badge-warn {
	border-color: rgba(245, 158, 11, 0.45);
	background: var(--ts-warn-soft) !important;
	color: var(--ts-warn) !important;
}

.ts-badge-err {
	border-color: rgba(239, 68, 68, 0.45);
	background: var(--ts-err-soft) !important;
	color: var(--ts-err) !important;
}

.ts-header-actions {
	display: flex;
	align-items: center;
	gap: 8px;
	flex-shrink: 0;
}

/* ==================== Sponsor Strip ==================== */
.ts-notice {
	margin: 12px 0 0;
	padding: 9px 0;
	border-top: 1px solid var(--ts-border);
	color: var(--ts-subtext);
	font-size: 12px;
	line-height: 1.5;
}

.ts-notice-body {
	display: grid;
	grid-template-columns: auto 1fr auto;
	align-items: center;
	gap: 10px;
}

.ts-notice-tag,
.ts-notice-cta {
	white-space: nowrap;
}

.ts-notice-cta {
	font-weight: 600;
}

/* ==================== Cards (Native Theme Signatures) ==================== */
.ts-card {
	background: var(--ts-surface);
	border: 1px solid var(--ts-border);
	border-radius: var(--ts-radius);
	padding: 14px 16px;
	margin-bottom: 12px;
	box-shadow: var(--ts-shadow);
}

/* ROG HUD 4-corner reticle brackets (from sdn_ROG.css) */
#app[skin="ROG"] .ts-card {
	background:
		linear-gradient(to left, rgba(255,255,255,0.75), rgba(255,255,255,0.75)) left top no-repeat,
		linear-gradient(to bottom, rgba(255,255,255,0.75), rgba(255,255,255,0.75)) left top no-repeat,
		linear-gradient(to left, rgba(255,255,255,0.75), rgba(255,255,255,0.75)) right top no-repeat,
		linear-gradient(to bottom, rgba(255,255,255,0.75), rgba(255,255,255,0.75)) right top no-repeat,
		linear-gradient(to left, rgba(255,255,255,0.75), rgba(255,255,255,0.75)) left bottom no-repeat,
		linear-gradient(to bottom, rgba(255,255,255,0.75), rgba(255,255,255,0.75)) left bottom no-repeat,
		linear-gradient(to left, rgba(255,255,255,0.75), rgba(255,255,255,0.75)) right bottom no-repeat,
		linear-gradient(to bottom, rgba(255,255,255,0.75), rgba(255,255,255,0.75)) right bottom no-repeat,
		var(--ts-surface);
	background-size: 1px 6px, 6px 1px, 1px 6px, 6px 1px, 1px 6px, 6px 1px, 1px 6px, 6px 1px, 100% 100%;
	border-color: rgba(255, 255, 255, 0.08);
}

#app[skin="ROG"] .ts-card-hero {
	background:
		linear-gradient(to left, #ff3535, #ff3535) left top no-repeat,
		linear-gradient(to bottom, #ff3535, #ff3535) left top no-repeat,
		linear-gradient(to left, #ff3535, #ff3535) right top no-repeat,
		linear-gradient(to bottom, #ff3535, #ff3535) right top no-repeat,
		linear-gradient(to left, #ff3535, #ff3535) left bottom no-repeat,
		linear-gradient(to bottom, #ff3535, #ff3535) left bottom no-repeat,
		linear-gradient(to left, #ff3535, #ff3535) right bottom no-repeat,
		linear-gradient(to bottom, #ff3535, #ff3535) right bottom no-repeat,
		var(--ts-surface);
	background-size: 1px 7px, 7px 1px, 1px 7px, 7px 1px, 1px 7px, 7px 1px, 1px 7px, 7px 1px, 100% 100%;
	border-color: rgba(255, 53, 53, 0.24);
}

/* TUF Tactical 4-corner amber brackets (from sdn_TUF.css) */
#app[skin="TUF"] .ts-card {
	background:
		linear-gradient(to left, #ff9e1b, #ff9e1b) left top no-repeat,
		linear-gradient(to bottom, #ff9e1b, #ff9e1b) left top no-repeat,
		linear-gradient(to left, #ff9e1b, #ff9e1b) right top no-repeat,
		linear-gradient(to bottom, #ff9e1b, #ff9e1b) right top no-repeat,
		linear-gradient(to left, #ff9e1b, #ff9e1b) left bottom no-repeat,
		linear-gradient(to bottom, #ff9e1b, #ff9e1b) left bottom no-repeat,
		linear-gradient(to left, #ff9e1b, #ff9e1b) right bottom no-repeat,
		linear-gradient(to bottom, #ff9e1b, #ff9e1b) right bottom no-repeat,
		var(--ts-surface);
	background-size: 1px 6px, 6px 1px, 1px 6px, 6px 1px, 1px 6px, 6px 1px, 1px 6px, 6px 1px, 100% 100%;
	border-color: rgba(255, 255, 255, 0.10);
}

#app[skin="TUF"] .ts-card-hero {
	border-color: rgba(255, 158, 27, 0.36);
}

/* TS 天选 crisp mint-teal top accent */
#app[skin="TS"] .ts-card-hero,
#app[skin="TX"] .ts-card-hero {
	border-color: rgba(46, 217, 195, 0.42);
	box-shadow: inset 0 2px 0 0 #2ed9c3, var(--ts-shadow);
}

.ts-card-head {
	display: flex;
	align-items: center;
	justify-content: space-between;
	gap: 10px;
	margin-bottom: 7px;
	padding-bottom: 8px;
	border-bottom: 1px solid var(--ts-border);
	flex-wrap: wrap;
}

/* Shared settings card. Only the selected panel and its status note are visible. */
.ts-tab-head {
	display: flex;
	align-items: center;
	justify-content: space-between;
	flex-wrap: wrap;
	gap: 6px 14px;
	border-bottom: 1px solid var(--ts-border);
	margin: -4px 0 11px;
}

.ts-tabs {
	display: flex;
	align-items: center;
	gap: 16px;
	max-width: 100%;
	flex-wrap: wrap;
}

.ts-tab {
	display: inline-flex;
	align-items: center;
	justify-content: center;
	gap: 7px;
	padding: 6px 5px 11px;
	margin: 0 0 -1px;
	border: 0;
	border-bottom: 2px solid transparent;
	background: transparent;
	color: var(--ts-subtext) !important;
	font-family: inherit;
	font-size: 14px;
	font-weight: 600;
	line-height: 20px;
	white-space: nowrap;
	cursor: pointer;
	transition: color .15s ease, border-color .15s ease;
}

.ts-tab .ts-icon {
	width: 16px;
	height: 16px;
}

.ts-tab:hover {
	color: var(--ts-text) !important;
	border-bottom-color: var(--ts-accent-border);
}

.ts-tab[aria-selected="true"] {
	color: var(--ts-text) !important;
	border-bottom-color: var(--ts-accent);
	font-weight: 700;
}

.ts-tab[aria-selected="true"] .ts-icon {
	color: var(--ts-link);
}

.ts-tab-head > .ts-card-sub {
	display: flex;
	align-items: center;
	gap: 8px;
	padding-bottom: 5px;
}

.ts-tab-head .ts-help-btn { flex-shrink: 0; }

.ts-card-title {
	font-size: 15px;
	font-weight: 700;
	color: var(--ts-text);
	display: flex;
	align-items: center;
	gap: 8px;
}

.ts-card-title:before {
	content: "";
	display: inline-block;
	width: 3px;
	height: 14px;
	background: var(--ts-accent);
	border-radius: 1px;
	flex-shrink: 0;
}

.ts-card-sub {
	font-size: 12px;
	line-height: 1.65;
	color: var(--ts-subtext);
	font-weight: 400;
}

/* ==================== Status Hero ==================== */
/* The mesh is decorative. Its motion follows the connection state, not byte counts. */
.ts-card-hero {
	position: relative;
	isolation: isolate;
	padding: 17px 18px 14px;
}

.ts-card-hero:before {
	content: "";
	position: absolute;
	inset: 1px;
	z-index: -1;
	border-radius: inherit;
	pointer-events: none;
	background: radial-gradient(ellipse at 29% -14%, rgba(var(--ts-halo), .14), transparent 65%),
		linear-gradient(115deg, rgba(var(--ts-halo), .035), transparent 70%), var(--ts-hero-bg);
}

.ts-mesh {
	display: none;
	position: absolute;
	z-index: -1;
	top: 1px;
	left: 45%;
	width: 33%;
	height: 91px;
	pointer-events: none;
	color: var(--ts-accent);
	opacity: .8;
}

.ts-mesh-signal { opacity: 0; }
.ts-mesh-glow { opacity: .15; }

@media (min-width: 760px) {
	.ts-card-hero.is-connected .ts-mesh { display: block; }
}

@media (min-width: 760px) and (prefers-reduced-motion: no-preference) {
	.ts-mesh-glow {
		transform-origin: 113px 49px;
		animation: ts-node-breathe 4.8s ease-in-out infinite;
	}
	.ts-mesh-signal {
		animation: ts-signal 7.6s linear infinite;
	}
	.ts-mesh-return {
		animation-name: ts-signal-return;
		animation-delay: -3.8s;
	}
	.ts-motion-paused .ts-mesh-glow,
	.ts-motion-paused .ts-mesh-signal {
		animation-play-state: paused;
	}
}

@keyframes ts-node-breathe {
	0%, 100% { opacity: .09; transform: scale(.8); }
	50% { opacity: .26; transform: scale(1.35); }
}

/* Positions match the junctions in the 250 × 96 SVG viewBox. */
@keyframes ts-signal {
	0% { opacity: 0; transform: translate(0px,53px); }
	17% { opacity: .85; transform: translate(52px,19px); }
	36% { opacity: 1; transform: translate(113px,49px); }
	52% { opacity: .85; transform: translate(163px,23px); }
	74%, 100% { opacity: 0; transform: translate(238px,46px); }
}

@keyframes ts-signal-return {
	0% { opacity: 0; transform: translate(244px,40px); }
	21% { opacity: .75; transform: translate(181px,74px); }
	43% { opacity: .95; transform: translate(113px,49px); }
	69%, 100% { opacity: 0; transform: translate(34px,83px); }
}

.ts-icon {
	width: 14px;
	height: 14px;
	flex: none;
	vertical-align: middle;
	pointer-events: none;
}

.ts-status-top {
	display: flex;
	align-items: center;
	justify-content: space-between;
	gap: 12px;
	flex-wrap: wrap;
}

.ts-status-main {
	display: flex;
	align-items: center;
	gap: 16px;
	min-width: 0;
	flex-wrap: wrap;
}

.ts-status-pill {
	display: inline-flex;
	align-items: center;
	gap: 6px;
	line-height: 1.4;
	padding: 3px 9px;
	border-radius: 999px;
	background: var(--ts-surface-alt);
	border: 1px solid var(--ts-border);
	font-size: 12px;
	font-weight: 600;
	color: var(--ts-muted);
	white-space: nowrap;
}

.ts-status-pill.is-running {
	background: var(--ts-ok-soft);
	border-color: rgba(34, 197, 94, 0.24);
	color: var(--ts-ok);
}

.ts-status-pill.is-warn {
	background: var(--ts-warn-soft);
	border-color: rgba(245, 158, 11, 0.28);
	color: var(--ts-warn);
}

.ts-dot {
	width: 7px;
	height: 7px;
	border-radius: 50%;
	background: #64748b !important;
	flex-shrink: 0;
	transition: all 0.25s ease;
}

.ts-dot.running {
	background: var(--ts-ok) !important;
}

.ts-dot.warn {
	background: var(--ts-warn) !important;
}

.ts-status-line {
	font-size: 13px;
	line-height: 1.5;
	color: var(--ts-muted);
}

.ts-status-pill.is-pending {
	color: var(--ts-link);
}

.ts-dot.pending {
	background: currentColor !important;
}

.ts-ip {
	display: inline-flex;
	align-items: center;
	gap: 9px;
	letter-spacing: .25px;
	background: transparent;
	border: 0;
	padding: 0;
	color: var(--ts-ip-color) !important;
	font: 600 27px/1.3 Consolas, monospace;
	cursor: copy;
	overflow-wrap: anywhere;
}

.ts-ip:after {
	content: "";
	width: 15px;
	height: 15px;
	flex: none;
	background: var(--ts-subtext);
	-webkit-mask: url("data:image/svg+xml,%3Csvg%20xmlns%3D%22http%3A%2F%2Fwww.w3.org%2F2000%2Fsvg%22%20viewBox%3D%220%200%2024%2024%22%20fill%3D%22none%22%20stroke%3D%22black%22%20stroke-width%3D%221.9%22%3E%3Crect%20x%3D%228%22%20y%3D%228%22%20width%3D%2212%22%20height%3D%2213%22%20rx%3D%222.5%22%2F%3E%3Cpath%20d%3D%22M5%2016H4a1.5%201.5%200%200%201-1.5-1.5V5A2.5%202.5%200%200%201%205%202.5h10A1.5%201.5%200%200%201%2016.5%204v1%22%2F%3E%3C%2Fsvg%3E") center/contain no-repeat;
}

.ts-ip:hover:after { background: currentColor; }

.ts-ip:hover {
	text-decoration: underline;
}

.ts-traffic {
	display: flex;
	align-items: center;
	gap: 22px;
	font-size: 12px;
	color: var(--ts-muted);
	margin-top: 9px;
	flex-wrap: wrap;
	font-variant-numeric: tabular-nums;
}

.ts-traffic .ts-icon {
	margin-right: 4px;
	color: var(--ts-subtext);
}

.ts-traffic b {
	margin-left: 6px;
}

.ts-iface-meta {
	margin-left: auto;
	color: var(--ts-subtext);
}

.ts-kpi-grid {
	display: grid;
	grid-template-columns: repeat(4, minmax(0, 1fr));
	padding: 10px 0;
	background: var(--ts-surface-alt);
	border-radius: var(--ts-radius-sm);
	font-variant-numeric: tabular-nums;
}

.ts-kpi-item {
	padding: 0 6px;
	display: flex;
	flex-direction: column;
	align-items: center;
	gap: 3px;
}

.ts-kpi-item + .ts-kpi-item {
	border-left: 1px solid var(--ts-border);
}

.ts-kpi-label {
	font-size: 12px;
	color: var(--ts-muted);
}

.ts-kpi-value {
	font-size: 14px;
	font-weight: 600;
	color: var(--ts-text);
}

.ts-master-switch {
	display: inline-flex;
	align-items: center;
	gap: 10px;
	padding: 5px 0 5px 8px;
	cursor: pointer;
	user-select: none;
}

.ts-master-switch-label {
	font-size: 13px;
	font-weight: 600;
	color: var(--ts-text);
}

/* Modern Pill Switch */
.ts-switch {
	position: relative;
	display: inline-block;
	width: 42px;
	height: 22px;
	flex-shrink: 0;
}

.ts-switch input {
	opacity: 0;
	width: 0;
	height: 0;
	position: absolute;
}

.ts-slider {
	position: absolute;
	cursor: pointer;
	top: 0;
	left: 0;
	right: 0;
	bottom: 0;
	background: rgba(148, 163, 184, 0.38) !important;
	border: 1px solid rgba(148, 163, 184, 0.45);
	border-radius: 999px;
	transition: 0.2s ease;
}

.ts-slider:before {
	position: absolute;
	content: "";
	height: 16px;
	width: 16px;
	left: 2px;
	bottom: 2px;
	background: #ffffff;
	border-radius: 50%;
	transition: 0.2s ease;
	box-shadow: 0 1px 3px rgba(0, 0, 0, 0.35);
}

.ts-switch input:checked + .ts-slider {
	background: var(--ts-switch-on) !important;
	border-color: var(--ts-accent);
}

.ts-switch input:checked + .ts-slider:before {
	transform: translateX(20px);
}

#app[skin="TUF"] .ts-switch input:checked + .ts-slider:before,
#app[skin="TS"] .ts-switch input:checked + .ts-slider:before {
	background: #202628;
}

.ts-switch input:focus-visible + .ts-slider,
.ts-wrap button:focus-visible,
.ts-wrap a:focus-visible {
	outline: 2px solid var(--ts-link);
	outline-offset: 3px;
}

.ts-switch input:disabled + .ts-slider {
	opacity: 0.5;
	cursor: not-allowed;
}

.ts-switch-sm {
	width: 36px;
	height: 20px;
}

.ts-switch-sm .ts-slider:before {
	width: 14px;
	height: 14px;
	left: 2px;
	bottom: 2px;
}

.ts-switch-sm input:checked + .ts-slider:before {
	transform: translateX(16px);
}

/* Subordinate switches stay distinct from the master switch. */
#tailscale_main .ts-switch input:checked:not(:disabled) + .ts-slider {
	background: var(--ts-switch-track) !important;
	border-color: var(--ts-switch-edge);
}

#tailscale_main .ts-switch input:checked:not(:disabled) + .ts-slider:before {
	background: var(--ts-switch-knob);
}

#app:not(.ts-ui-light) #tailscale_main .ts-switch input:not(:checked):not(:disabled) + .ts-slider {
	background: rgba(128,137,153,.16) !important;
	border-color: rgba(174,182,195,.37);
}

#app:not(.ts-ui-light) #tailscale_main .ts-switch input:not(:checked):not(:disabled) + .ts-slider:before {
	background: #c2cbd5;
}

/* Disabled form controls do not receive clicks. The help button covers only the locked control. */
.ts-guard {
	position: relative;
	display: inline-flex;
	flex-shrink: 0;
}

.ts-guard > .ts-btn {
	width: 100%;
}

.ts-lock-help {
	display: none;
	position: absolute;
	inset: 0;
	width: 100%;
	height: 100%;
	z-index: 1;
	padding: 0;
	border: 0;
	background: transparent !important;
	cursor: not-allowed;
}

.ts-guard.is-locked > .ts-lock-help {
	display: block;
}

.ts-guard.is-locked .ts-master-switch-label,
.ts-guard.is-locked .ts-btn:disabled {
	color: var(--ts-muted) !important;
}

.ts-guard.is-locked .ts-btn:disabled,
.ts-guard.is-locked .ts-switch input:disabled + .ts-slider {
	background: var(--ts-surface-alt) !important;
	opacity: 1;
	border: 1px dashed var(--ts-border);
}

.ts-guard.is-locked .ts-switch input:disabled + .ts-slider:before {
	background: var(--ts-muted) !important;
	opacity: .65;
	box-shadow: none;
}

.ts-guard.is-locked .ts-btn:before,
.ts-guard.is-locked .ts-slider:after {
	content: "";
	display: block;
	width: 13px;
	height: 13px;
	background: var(--ts-warn);
	-webkit-mask: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 16 16'%3E%3Cg fill='none' stroke='black' stroke-width='1.7'%3E%3Crect x='2.8' y='6.8' width='10.4' height='7.5' rx='1.6'/%3E%3Cpath d='M5 7V5a3 3 0 0 1 6 0v2M8 9v3'/%3E%3C/g%3E%3C/svg%3E") center/contain no-repeat;
}

.ts-guard.is-locked .ts-slider:after {
	position: absolute;
	top: 50%;
	transform: translateY(-50%);
	right: 3px;
}

.ts-guard.is-locked input:checked + .ts-slider:after {
	left: 3px;
	right: auto;
}

#ts_live_note.is-locked {
	color: var(--ts-warn);
}

#app.ts-ui-light .ts-guard,
#app.ts-ui-light #ts_live_note {
	--ts-warn: #935600;
}

.ts-status-bottom {
	margin-top: 14px;
	padding-top: 12px;
	border-top: 1px solid var(--ts-border);
	display: flex;
	align-items: center;
	justify-content: space-between;
	gap: 8px;
	flex-wrap: wrap;
}

.ts-quick-actions {
	display: flex;
	align-items: center;
	gap: 10px;
	flex-wrap: wrap;
}

/* ==================== Buttons ==================== */
.ts-btn {
	display: inline-flex;
	align-items: center;
	justify-content: center;
	gap: 5px;
	padding: 6px 12px;
	border-radius: var(--ts-radius-sm);
	border: 1px solid var(--ts-border);
	background: rgba(255, 255, 255, 0.07);
	color: var(--ts-text) !important;
	font-size: 12px;
	font-weight: 500;
	cursor: pointer;
	text-decoration: none;
	transition: all 0.18s ease;
	line-height: 1.3;
	white-space: nowrap;
}

#app.ts-ui-light .ts-btn {
	background: rgba(15, 23, 42, 0.05);
}

.ts-btn:hover {
	border-color: var(--ts-accent-border);
	background: var(--ts-accent-soft);
	color: var(--ts-link) !important;
	text-decoration: none;
}

.ts-btn:disabled {
	opacity: 0.48;
	cursor: not-allowed;
	transform: none !important;
}

.ts-btn-primary {
	border: 1px solid var(--ts-btn-border);
	background: var(--ts-btn-bg);
	color: var(--ts-btn-text) !important;
	font-weight: 600;
	padding: 6px 14px;
	font-size: 12.5px;
}

.ts-btn-primary:hover {
	border-color: var(--ts-accent);
	background: var(--ts-btn-hover);
	color: var(--ts-btn-text) !important;
}

.ts-btn-back {
	height: 32px;
	padding: 3px 8px;
	gap: 7px;
	background: transparent;
	color: var(--ts-muted) !important;
}

.ts-back-icon {
	width: 16px;
	height: 16px;
	color: var(--ts-link);
	flex-shrink: 0;
	transition: transform 0.18s ease;
}

.ts-btn-back:hover .ts-back-icon {
	transform: translateX(-2px);
}

.ts-btn-sm {
	padding: 4px 10px;
	font-size: 12px;
	min-height: 29px;
}

.ts-quick-actions .ts-btn-tool {
	gap: 8px;
	min-height: 36px;
	padding: 7px 15px;
	font-size: 13px;
	font-weight: 600;
	line-height: 18px;
	border-color: rgba(var(--ts-halo), .56);
	background: rgba(var(--ts-halo), .10);
}

.ts-btn-tool .ts-icon {
	width: 17px;
	height: 17px;
	color: var(--ts-link);
}

/* When the core is stopped, network check remains available. */
#tailscale_status_btn:enabled,
#tailscale_status_btn:disabled + #tailscale_netcheck_btn {
	background: var(--ts-tool-fill);
	border-color: var(--ts-tool-fill);
	color: var(--ts-tool-ink) !important;
}

#tailscale_status_btn:enabled .ts-icon,
#tailscale_status_btn:disabled + #tailscale_netcheck_btn .ts-icon {
	color: inherit;
}

.ts-btn-tool:enabled:hover {
	filter: brightness(1.12);
	border-color: var(--ts-accent);
	color: var(--ts-text) !important;
}

.ts-btn-tool:enabled:active { transform: translateY(1px); }

.ts-quick-actions .ts-btn-quiet {
	border-color: transparent;
	background: transparent;
	min-height: 30px;
	padding: 4px 6px;
	color: var(--ts-muted) !important;
}

.ts-quick-actions .ts-btn-quiet:enabled:hover,
.ts-quick-actions a.ts-btn-quiet:hover {
	background: var(--ts-accent-soft);
	border-color: var(--ts-border);
	color: var(--ts-text) !important;
}

.ts-quick-actions:last-child { gap: 5px; }
.ts-quick-actions .ts-guard { margin-left: 6px; }
.ts-guard .ts-btn-quiet:enabled { border-color: var(--ts-border); }
.ts-guard.is-locked .ts-btn .ts-icon { display: none; }

.ts-help-btn {
	display: inline-flex;
	align-items: center;
	justify-content: center;
	width: 17px;
	height: 17px;
	padding: 0;
	border-radius: 50%;
	border: 1px solid var(--ts-border);
	background: transparent;
	color: var(--ts-subtext) !important;
	font-size: 11px;
	font-weight: 500;
	line-height: 1;
	cursor: pointer;
	transition: all 0.18s ease;
	flex-shrink: 0;
}

.ts-help-btn:hover {
	border-color: var(--ts-accent);
	background: var(--ts-accent-soft);
	color: var(--ts-accent) !important;
}

/* ==================== Network settings ==================== */
.ts-setting-list {
	display: flex;
	flex-direction: column;
}

.ts-setting-row {
	display: flex;
	align-items: center;
	justify-content: space-between;
	min-height: 50px;
	gap: 12px;
	border-bottom: 1px solid rgba(255, 255, 255, 0.10);
}
#app.ts-ui-light .ts-setting-row {
	border-bottom-color: var(--ts-border);
}

.ts-setting-row:first-child {
	margin-top: -5px;
}

.ts-setting-row:last-child {
	border-bottom: none;
	margin-bottom: -6px;
}

.ts-setting-info {
	min-width: 0;
}

.ts-setting-title-line {
	display: flex;
	align-items: center;
	flex-wrap: wrap;
	gap: 8px;
}

.ts-setting-title {
	font-size: 14px;
	font-weight: 600;
	color: var(--ts-text);
	white-space: nowrap;
}

/* All controls share the same right edge, including IPv6 and the route editor. */
.ts-setting-ctrl {
	display: flex;
	align-items: center;
	justify-content: flex-end;
	gap: 14px;
	flex-shrink: 0;
}

.ts-proto-group {
	display: flex;
	align-items: center;
	gap: 37px;
}

.ts-toggle-chip {
	display: inline-flex;
	align-items: center;
	gap: 10px;
	min-height: 30px;
	padding: 0;
	margin: 0;
	font-size: 13px;
	font-weight: 500;
	color: var(--ts-muted);
	cursor: pointer;
	user-select: none;
}

.ts-setting-ctrl .ts-switch-sm {
	margin: 0;
}

.ts-setting-ctrl .ts-slider::after {
	content: "";
	position: absolute;
	inset: -8px 0;
}

.ts-setting-route .ts-setting-info {
	flex-shrink: 0;
}

.ts-route-box {
	min-width: 0;
	flex-shrink: 1;
}

.ts-route-box-label {
	font-size: 12px;
	font-weight: 600;
	color: var(--ts-text);
}

.ts-route-box code {
	display: block;
	min-width: 0;
	max-width: 265px;
	overflow: hidden;
	white-space: nowrap;
	text-overflow: ellipsis;
	font: 500 13px/1.5 Consolas, "Microsoft YaHei", monospace;
	letter-spacing: .1px;
	color: var(--ts-muted);
}

.ts-route-edit {
	display: inline-flex;
	align-items: center;
	gap: 6px;
	min-height: 30px;
	min-width: 0;
	padding: 0;
	border: 0;
	background: transparent;
	color: var(--ts-link) !important;
	font: inherit;
	font-size: 12.5px;
	white-space: nowrap;
	text-align: left;
	cursor: pointer;
}

.ts-route-edit code {
	color: var(--ts-link);
}

.ts-route-count,
.ts-route-edit svg {
	flex-shrink: 0;
}

.ts-route-edit:hover code,
.ts-route-edit[aria-expanded="true"] code {
	color: var(--ts-link);
	text-decoration: underline;
	text-underline-offset: 3px;
}

.ts-route-count {
	padding: 0 5px;
	border-radius: var(--ts-radius-sm);
	background: var(--ts-accent-soft);
	font: 600 11px/18px Consolas, monospace;
	white-space: nowrap;
}

.ts-route-editor {
	margin-top: 10px;
	min-width: 0;
	padding: 10px 12px;
	border-radius: var(--ts-radius-sm);
	background: var(--ts-surface-alt);
}

.ts-route-editor .ts-input {
	display: block;
	margin: 6px 0 9px;
	padding: 8px;
	min-height: 38px;
	max-height: 150px;
	font: 13px/1.55 Consolas, monospace;
	overflow-wrap: anywhere;
	resize: vertical;
}

.ts-route-editor-foot {
	display: flex;
	align-items: center;
	flex-wrap: wrap;
	gap: 6px;
}

.ts-route-editor-foot .ts-card-sub {
	flex: 1 1 240px;
}

.ts-route-editor-foot .ts-btn:first-of-type {
	margin-left: auto;
}

.ts-route-preview {
	white-space: pre-line;
	overflow-wrap: anywhere;
	max-height: 62vh;
	overflow: auto;
	color: var(--ts-text);
	font: 12px/1.6 Consolas, monospace;
}

.ts-route-pending {
	margin-top: 8px;
	color: var(--ts-warn);
	font-size: 12px;
}

/* Inputs & Selects */
.ts-input,
.ts-select {
	height: 30px;
	padding: 0 9px;
	border-radius: var(--ts-radius-sm);
	border: 1px solid var(--ts-input-border);
	background: var(--ts-input-bg);
	color: var(--ts-input-text);
	font-size: 12px;
	outline: none;
	transition: border-color 0.18s ease, box-shadow 0.18s ease;
}

.ts-input {
	width: 100%;
	min-width: 0;
}

.ts-input:focus,
.ts-select:focus {
	border-color: var(--ts-accent);
	box-shadow: 0 0 0 2px var(--ts-accent-soft);
}

.ts-input:disabled,
.ts-select:disabled {
	opacity: 0.48;
	cursor: not-allowed;
}

.ts-select option {
	background: #1b262c;
	color: #f8fafc;
}

#app.ts-ui-light .ts-select option {
	background: #ffffff;
	color: #0f172a;
}

/* Floating Route Tooltip */
.ts-route-tip {
	position: fixed;
	z-index: 10040;
	max-width: min(340px, calc(100vw - 24px));
	padding: 8px 11px;
	border-radius: var(--ts-radius-sm);
	border: 1px solid var(--ts-accent-border);
	background: var(--ts-modal-bg);
	box-shadow: 0 10px 24px rgba(0, 0, 0, 0.42);
	color: var(--ts-text);
	font-size: 11.5px;
	line-height: 1.5;
	pointer-events: none;
	overflow-wrap: break-word;
	text-align: left;
}

.ts-route-tip[hidden] {
	display: none;
}

/* Memory Bar */
.ts-mem-bar {
	display: flex;
	align-items: center;
	justify-content: space-between;
	gap: 10px;
	flex-wrap: wrap;
	margin: 10px 0 12px;
}

.ts-mem-controls {
	display: flex;
	align-items: center;
	gap: 10px;
	flex-wrap: wrap;
}

.ts-mem-select {
	min-width: 152px;
	height: 32px;
}

.ts-mem-note {
	font-size: 12px;
	color: var(--ts-subtext);
}

/* ==================== Interface Table ==================== */
.ts-table-wrap {
	width: 100%;
	overflow-x: auto;
	border: 1px solid var(--ts-border);
	border-radius: var(--ts-radius-sm);
}

.ts-table {
	width: 100%;
	border-collapse: collapse;
	font-size: 12px;
	font-variant-numeric: tabular-nums;
}

#app .ts-table th {
	background: var(--ts-surface-alt);
	color: var(--ts-muted);
	font-weight: 600;
	text-align: left;
	padding: 8px 10px;
	border-bottom: 1px solid var(--ts-border);
	white-space: nowrap;
}

.ts-table td {
	padding: 8px 10px;
	border-bottom: 1px solid var(--ts-border);
	color: var(--ts-text);
	vertical-align: middle;
	word-break: break-word;
}

.ts-table tbody tr:last-child td {
	border-bottom: none;
}

.ts-table tbody tr:hover {
	background: var(--ts-accent-soft);
}

.ts-mono {
	font-family: "JetBrains Mono", Consolas, "Lucida Console", monospace;
	font-size: 11.5px;
}

/* ==================== Custom Scrollbars ==================== */
.ts-modal-textarea::-webkit-scrollbar,
.ts-help-scroll::-webkit-scrollbar,
.ts-table-wrap::-webkit-scrollbar {
	width: 6px;
	height: 6px;
}

.ts-modal-textarea::-webkit-scrollbar-track,
.ts-help-scroll::-webkit-scrollbar-track,
.ts-table-wrap::-webkit-scrollbar-track {
	background: transparent;
}

.ts-modal-textarea::-webkit-scrollbar-thumb,
.ts-help-scroll::-webkit-scrollbar-thumb,
.ts-table-wrap::-webkit-scrollbar-thumb {
	background: rgba(255, 255, 255, 0.18);
	border-radius: 3px;
}

.ts-modal-textarea::-webkit-scrollbar-thumb:hover,
.ts-help-scroll::-webkit-scrollbar-thumb:hover,
.ts-table-wrap::-webkit-scrollbar-thumb:hover {
	background: var(--ts-accent-border);
}

.ts-modal-textarea::-webkit-scrollbar-corner,
.ts-help-scroll::-webkit-scrollbar-corner,
.ts-table-wrap::-webkit-scrollbar-corner {
	background: transparent;
}

#app.ts-ui-light .ts-modal-textarea::-webkit-scrollbar-thumb,
#app.ts-ui-light .ts-help-scroll::-webkit-scrollbar-thumb,
#app.ts-ui-light .ts-table-wrap::-webkit-scrollbar-thumb {
	background: rgba(15, 23, 42, 0.20);
}

#app.ts-ui-light .ts-modal-textarea::-webkit-scrollbar-thumb:hover,
#app.ts-ui-light .ts-help-scroll::-webkit-scrollbar-thumb:hover,
#app.ts-ui-light .ts-table-wrap::-webkit-scrollbar-thumb:hover {
	background: rgba(15, 23, 42, 0.42);
}

@supports not selector(::-webkit-scrollbar) {
	.ts-modal-textarea,
	.ts-help-scroll,
	.ts-table-wrap {
		scrollbar-width: thin;
		scrollbar-color: rgba(255, 255, 255, 0.22) transparent;
	}
}

/* ==================== Modals ==================== */
.ts-modal-mask {
	position: fixed;
	top: 0;
	left: 0;
	right: 0;
	bottom: 0;
	z-index: 9999;
	background: rgba(5, 10, 14, 0.72);
	display: flex;
	align-items: center;
	justify-content: center;
	padding: 16px;
}

.ts-modal {
	width: 720px;
	max-width: 96vw;
	max-height: 88vh;
	display: flex;
	flex-direction: column;
	background: var(--ts-modal-bg);
	border: 1px solid var(--ts-accent-border);
	border-radius: var(--ts-radius);
	box-shadow: 0 18px 48px rgba(0, 0, 0, 0.55);
	color: var(--ts-text);
	overflow: hidden;
}

.ts-modal-wide {
	width: 840px;
}

#app[skin="ROG"] .ts-modal {
	border: 1px solid transparent;
	border-image: linear-gradient(88.88deg, #0a5edb 20%, #db0a2c 86%) 1;
}

#app[skin="TUF"] .ts-modal {
	border-color: #ff9e1b;
}

#app[skin="TS"] .ts-modal,
#app[skin="TX"] .ts-modal {
	border-color: #2ed9c3;
}

.ts-modal-head {
	display: flex;
	align-items: center;
	justify-content: space-between;
	gap: 10px;
	padding: 12px 16px;
	border-bottom: 1px solid var(--ts-border);
	background: var(--ts-surface-alt);
}

.ts-modal-title {
	font-size: 14px;
	font-weight: 700;
	display: flex;
	align-items: center;
	gap: 8px;
}

.ts-modal-close {
	width: 28px;
	height: 28px;
	border-radius: 6px;
	border: 1px solid var(--ts-border);
	background: transparent;
	color: var(--ts-muted);
	font-size: 16px;
	line-height: 1;
	cursor: pointer;
}

.ts-modal-close:hover {
	color: var(--ts-text);
	border-color: var(--ts-accent-border);
}

.ts-modal-body {
	padding: 14px 16px;
	display: flex;
	flex-direction: column;
	gap: 8px;
	flex: 1;
	min-height: 0;
}

.ts-modal-note {
	font-size: 12px;
	color: var(--ts-muted);
}

.ts-modal-textarea {
	width: 100%;
	height: 360px;
	max-height: 58vh;
	padding: 10px 12px;
	border-radius: var(--ts-radius-sm);
	border: 1px solid var(--ts-input-border);
	background: var(--ts-code-bg);
	color: var(--ts-code-text);
	font-family: "JetBrains Mono", Consolas, "Lucida Console", monospace;
	font-size: 11.5px;
	line-height: 1.5;
	resize: none;
	outline: none;
	white-space: pre-wrap;
	word-break: break-word;
	overflow: auto;
}

.ts-modal-textarea.is-nowrap {
	white-space: pre;
	word-break: normal;
	font-size: 11px;
}

.ts-help-scroll {
	max-height: 62vh;
	overflow-y: auto;
	padding-right: 4px;
	font-size: 12.5px;
	line-height: 1.65;
	color: var(--ts-text);
	text-align: left;
}

.ts-help-content p {
	margin: 0 0 10px;
}

.ts-help-content p:last-child {
	margin-bottom: 0;
}

.ts-help-content h4 {
	margin: 12px 0 6px;
	font-size: 13px;
	font-weight: 700;
	color: var(--ts-accent);
}

.ts-help-content ul,
.ts-help-content ol {
	margin: 4px 0 10px 18px;
	padding: 0;
}

.ts-help-content li {
	margin-bottom: 5px;
}

.ts-help-content pre {
	margin: 8px 0 10px;
	padding: 10px 12px;
	border-radius: var(--ts-radius-sm);
	border: 1px solid var(--ts-input-border);
	background: var(--ts-code-bg);
	color: var(--ts-code-text);
	font-family: "JetBrains Mono", Consolas, "Lucida Console", monospace;
	font-size: 11.5px;
	line-height: 1.5;
	white-space: pre-wrap;
	overflow-wrap: anywhere;
}

.ts-help-content a {
	color: var(--ts-accent);
	text-decoration: underline;
}

.ts-help-callout {
	padding: 8px 11px;
	margin: 8px 0;
	border-radius: var(--ts-radius-sm);
	background: var(--ts-warn-soft);
	border: 1px solid rgba(245, 158, 11, 0.42);
	font-size: 12px;
}

.ts-modal-foot {
	display: flex;
	align-items: center;
	justify-content: flex-end;
	gap: 8px;
	padding: 10px 16px;
	border-top: 1px solid var(--ts-border);
	background: var(--ts-surface-alt);
	flex-wrap: wrap;
}

/* ==================== Toast ==================== */
.ts-toast {
	position: fixed;
	left: 50%;
	top: 50%;
	transform: translate(-50%, -50%);
	width: max-content;
	box-sizing: border-box;
	pointer-events: none;
	overflow-wrap: anywhere;
	z-index: 10050;
	display: inline-flex;
	align-items: center;
	gap: 8px;
	max-width: min(440px, calc(100vw - 32px));
	padding: 9px 15px;
	border-radius: var(--ts-radius);
	background: var(--ts-modal-bg);
	border: 1px solid var(--ts-accent);
	color: var(--ts-text);
	font-size: 12.5px;
	font-weight: 500;
	box-shadow: 0 10px 28px rgba(0, 0, 0, 0.45);
}

.ts-spinner {
	width: 14px;
	height: 14px;
	border: 2px solid var(--ts-accent-soft);
	border-top-color: var(--ts-accent);
	border-radius: 50%;
	animation: ts-spin 0.75s linear infinite;
	flex-shrink: 0;
}

@keyframes ts-spin {
	to { transform: rotate(360deg); }
}

@media (max-width: 759px) {
	#app #FormTitle { width: 100%; table-layout: fixed; }
	#app #FormTitle .ts-wrap { padding: 12px; }
	.ts-header { gap: 6px; flex-wrap: wrap; }
	.ts-title { font-size: 16px; }
	.ts-title-group { gap: 5px; }
	.ts-back-icon { display: none; }
	.ts-btn-back { font-size: 11px; padding: 4px; }
	.ts-card { padding: 12px; }
	.ts-status-top, .ts-status-main { gap: 6px; }
	.ts-status-main { flex: 1; }
	.ts-master-switch-label, .ts-iface-meta { display: none; }
	.ts-ip { font-size: 22px; gap: 5px; }
	.ts-status-line { font-size: 12px; }
	.ts-traffic { gap: 4px 12px; font-size: 11px; }
	.ts-setting-title { font-size: 13px; }
	.ts-setting-title-line { gap: 6px; }
	.ts-setting-ctrl { gap: 10px; }
	.ts-proto-group { gap: 18px; }
	.ts-toggle-chip { gap: 7px; font-size: 12px; }
	.ts-route-box code { font-size: 12px; }
	.ts-status-bottom, .ts-quick-actions, .ts-mem-controls { gap: 6px; }
	.ts-btn.ts-btn-sm { padding: 6px 8px; min-height: 34px; }
	.ts-help-btn { width: 24px; height: 24px; }
	.ts-card-head { gap: 3px; }
	.ts-kpi-grid { grid-template-columns: 1fr 1fr; gap: 12px 0; }
	.ts-kpi-grid .ts-kpi-item:nth-child(3) { border: none; }
}

@media (max-width: 680px) {
	.ts-tab-head { gap: 7px; margin-bottom: 9px; }
	.ts-tabs { flex-wrap: nowrap; overflow-x: auto; width: 100%; gap: 12px; }
	.ts-tab { padding: 7px 5px 9px; margin-bottom: 0; flex-shrink: 0; }
	.ts-tab-head > .ts-card-sub { width: 100%; padding-bottom: 7px; }
	.ts-quick-actions { width: 100%; }
	.ts-quick-actions .ts-guard { margin-left: 0; }
	.ts-quick-actions > .ts-btn, .ts-quick-actions > .ts-guard { flex: 1; }
	.ts-quick-actions .ts-btn { min-height: 34px; }
	.ts-quick-actions .ts-btn-tool { min-height: 36px; padding: 5px 3px; font-size: 12px; gap: 4px; }
	.ts-quick-actions .ts-btn-quiet { padding: 5px 2px; }
	.ts-quick-actions .ts-btn-quiet .ts-icon { display: none; }
	.ts-btn-tool .ts-icon { width: 15px; height: 15px; }
}

@media (max-width: 450px) {
	.ts-meta-row .ts-badge { font-size: 11px; }
	.ts-notice-body { gap: 5px; align-items: start; font-size: 11.5px; line-height: 18px; }
	.ts-route-editor-foot .ts-card-sub { flex-basis: 100%; }
	.ts-route-editor-foot .ts-btn { padding-inline: 12px; }
	.ts-route-edit { font-size: 12px; gap: 4px; }
	.ts-route-count { padding-inline: 3px; }
	.ts-setting-row .ts-help-btn { width: 20px; height: 20px; }
	.ts-ip { font-size: 20px; }
	.ts-traffic .ts-icon { display: none; }
	.ts-setting-row { gap: 8px; }
	.ts-mem-note { font-size: 11.5px; }
}

@media (max-width: 372px) {
	.ts-setting-title { font-size: 12px; }
	.ts-proto-group { gap: 10px; }
	.ts-setting-ctrl, .ts-toggle-chip { gap: 5px; }
	.ts-ip { font-size: 18px; }
	.ts-btn-tool .ts-icon { display: none; }
}

/* Peer observation */
#tailscale_monitor {
	--mon-up: var(--ts-link);
	--mon-down: #64e5bb;
	--mon-alert: #ffd37d;
	color: var(--ts-text);
	font-variant-numeric: tabular-nums;
	padding: 4px 0 1px;
}
#app[skin="ROG"] #tailscale_monitor { --mon-up: #ff8289; }
#app[skin="TUF"] #tailscale_monitor { --mon-down: #77dcff; }
#app[skin="TS"] #tailscale_monitor,
#app[skin="TX"] #tailscale_monitor { --mon-down: #bbb1ff; }
body#app.ts-ui-light #tailscale_monitor { --mon-up: #0757a6; --mon-down: #087158; --mon-alert: #a44700; }
#tailscale_monitor [hidden] { display: none !important; }
#tailscale_monitor span { color: inherit; background: transparent; }
#tailscale_monitor .mon-controls,
#tailscale_monitor .mon-flows {
	display: grid;
	grid-template-columns: repeat(2, minmax(0, 1fr));
	gap: 16px;
}
#tailscale_monitor .mon-controls label {
	display: flex;
	align-items: center;
	gap: 10px;
	white-space: nowrap;
	font-weight: 600;
	min-width: 0;
}
#tailscale_monitor select {
	flex: 1 1 auto;
	min-width: 0;
	width: 100%;
	height: 32px;
	font-weight: normal;
	text-overflow: ellipsis;
}
#tsmon-note {
	margin-top: 12px;
	padding: 8px 12px;
	color: var(--ts-text);
	border-left: 3px solid var(--ts-accent);
	background: var(--ts-accent-soft);
	overflow-wrap: anywhere;
}
#tsmon-empty {
	display: flex;
	flex-direction: column;
	align-items: center;
	padding: 28px 8px 20px;
	gap: 6px;
	color: var(--ts-muted);
	text-align: center;
}
#tsmon-empty svg { color: var(--ts-link); }
#tsmon-empty strong { font-size: 15px; }
#tailscale_monitor .mon-route {
	display: grid;
	grid-template-columns: minmax(0, 1fr) auto minmax(0, 1fr);
	align-items: center;
	gap: 12px;
	margin: 18px 0 3px;
	font-size: 14px;
	font-weight: 600;
	overflow-wrap: anywhere;
}
#tsmon-self, #tsmon-remote { display: flex; gap: 12px; align-items: center; }
#tsmon-remote { text-align: right; }
#tsmon-self::after, #tsmon-remote::before {
	content: "";
	flex: 1 0 12px;
	border-top: 1px dashed var(--ts-accent-border);
}
#tailscale_monitor #tsmon-path {
	border-radius: var(--ts-radius-pill);
	padding: 3px 11px;
	font-size: 12px;
	color: var(--ts-muted);
	background: var(--ts-surface-alt);
}
#tailscale_monitor #tsmon-path[data-path="direct"] { color: var(--ts-ok); background: var(--ts-ok-soft); }
#tailscale_monitor #tsmon-path[data-path="peer-relay"],
#tailscale_monitor #tsmon-path[data-path="derp"] { color: var(--ts-link); background: var(--ts-accent-soft); }
#tsmon-endpoint { text-align: center; color: var(--ts-muted); font-size: 12px; overflow-wrap: anywhere; }
#tailscale_monitor .mon-flows {
	margin-top: 15px;
	gap: 0;
	padding: 14px 0 10px;
	border-top: 1px solid var(--ts-border);
}
#tailscale_monitor .mon-tx { --series: var(--mon-up); }
#tailscale_monitor .mon-rx { --series: var(--mon-down); }
#tailscale_monitor .mon-flows > div {
	display: flex;
	align-items: center;
	justify-content: space-between;
	gap: 2px 8px;
	flex-wrap: wrap;
}
#tailscale_monitor .mon-flows > .mon-tx { padding-right: 16px; border-right: 1px solid var(--ts-border); }
#tailscale_monitor .mon-flows > .mon-rx { padding-left: 16px; }
#tailscale_monitor .mon-flows > div > div { display: flex; align-items: center; flex-wrap: wrap; gap: 6px; }
#tailscale_monitor .mon-flows i { width: 16px; border-top: 3px solid var(--series); }
#tailscale_monitor .mon-rx i { border-top-style: dashed; }
#tailscale_monitor .mon-flows strong { font-size: 19px; line-height: 1.4; color: var(--series); white-space: nowrap; }
#tailscale_monitor .mon-flows span, #tsmon-since, #tsmon-pairnote, #tailscale_monitor .mon-heading span {
	font-size: 12px;
	color: var(--ts-muted);
}
#tailscale_monitor .mon-chart {
	display: grid;
	grid-template-columns: auto minmax(0, 1fr);
	gap: 4px 12px;
	margin: 4px 0 8px;
	padding: 12px 14px 8px;
	border-radius: var(--ts-radius-sm);
	background: var(--ts-surface-alt);
	color: var(--ts-muted);
	font-size: 11px;
}
#tailscale_monitor .mon-chart svg { width: 100%; height: 100px; fill: none; }
#tailscale_monitor .mon-chart path { vector-effect: non-scaling-stroke; stroke: var(--series); stroke-width: 2; stroke-linejoin: round; stroke-linecap: round; }
#tailscale_monitor .mon-chart .mon-grid { stroke: var(--ts-border); stroke-width: 1; }
#tsmon-rxline { stroke-dasharray: 5 5; }
#tailscale_monitor .mon-scale, #tailscale_monitor figcaption { display: flex; justify-content: space-between; }
#tailscale_monitor .mon-scale { flex-direction: column; text-align: right; }
#tailscale_monitor figcaption { grid-column: 2; }
#tailscale_monitor .mon-heading {
	display: flex;
	gap: 4px 12px;
	flex-wrap: wrap;
	align-items: baseline;
	border-top: 1px solid var(--ts-border);
	margin: 16px 0 10px;
	padding-top: 14px;
}
#tailscale_monitor .mon-heading strong { font-size: 14px; }
#tailscale_monitor .mon-metrics {
	display: grid;
	grid-template-columns: repeat(3, minmax(0, 1fr));
	font-size: 12px;
	color: var(--ts-muted);
}
#tsmon-direction .mon-metrics { grid-template-columns: repeat(2, minmax(0, 1fr)); }
#tailscale_monitor .mon-metrics > div { overflow-wrap: anywhere; padding: 0 14px; border-left: 1px solid var(--ts-border); }
#tailscale_monitor .mon-metrics > div:first-child { padding-left: 0; border: 0; }
#tailscale_monitor .mon-metrics > div:last-child { padding-right: 0; }
#tailscale_monitor .mon-metrics strong { display: block; font-size: 18px; margin-top: 3px; }
#tailscale_monitor .mon-metrics strong[data-loss="yes"] { color: var(--mon-alert); }
#tailscale_monitor .mon-metrics small { font-size: 11px; }
#tsmon-pairnote { margin-top: 10px; }
@media (max-width: 680px) {
	#tailscale_monitor .mon-controls { grid-template-columns: minmax(0, 1fr); gap: 10px; }
	#tailscale_monitor .mon-route { gap: 6px; font-size: 12px; }
	#tsmon-self, #tsmon-remote { display: block; }
	#tsmon-self::after, #tsmon-remote::before { display: none; }
	#tailscale_monitor .mon-flows > div { display: block; }
	#tailscale_monitor .mon-flows > .mon-tx { padding-right: 7px; }
	#tailscale_monitor .mon-flows > .mon-rx { padding-left: 7px; }
	#tailscale_monitor .mon-flows strong { width: 100%; font-size: 15px; }
	#tailscale_monitor .mon-flows span { font-size: 11px; }
	#tailscale_monitor .mon-metrics > div { padding: 0 6px; }
	#tailscale_monitor .mon-metrics strong { font-size: 15px; }
	#tailscale_monitor .mon-chart { padding: 9px 7px 5px; gap: 3px 6px; }
}
@media (max-width: 420px) {
	#ts_settings_tabs { gap: 0; justify-content: space-between; }
	#ts_settings_tabs .ts-tab { font-size: 13px; padding-inline: 2px; gap: 4px; }
}
@media (max-width: 355px) {
	#ts_settings_tabs .ts-icon { display: none; }
}
</style>
<script src="/res/tailscale-monitor.js?v=8e343de7552b"></script>
<script type="text/javascript">
var odm = '<% nvram_get("productid"); %>';
var lan_ipaddr = '<% nvram_get("lan_ipaddr"); %>';
var params_chk = [
	'tailscale_enable',
	'tailscale_ipv4_enable',
	'tailscale_ipv6_enable',
	'tailscale_advertise_routes',
	'tailscale_custom_routes',
	'tailscale_accept_routes',
	'tailscale_exit_node',
	'tailscale_peer_relay',
	'tailscale_proxy_compat'
];
var snatState = null;
var snatPending = false;
var livePending = false;
var submittingSettings = false;
var customEditing = false;
var customList = "";
var liveSwitches = {
	tailscale_ipv4_enable: ["ipv4", "IPv4"],
	tailscale_ipv6_enable: ["ipv6", "IPv6"],
	tailscale_advertise_routes: ["advertise_routes", "LAN 网段宣告"],
	tailscale_custom_routes: ["custom_routes", "自定义网段宣告"],
	tailscale_accept_routes: ["accept_routes", "接受路由表"],
	tailscale_peer_relay: ["relay", "Peer Relay"],
	tailscale_exit_node: ["exit", "互联网出口"],
	tailscale_proxy_compat: ["compat", "透明代理兼容模式"]
};
var refreshAfterLog = false;
var logTimer = null;
var logRequest = null;
var currentLogFlag = 0;
var currentCmdType = "";
var currentCmdFilename = "tailscale.txt";
var statusPollTimer = null;
var toastTimer = null;
var memorySample = null;
var memoryRunning = false;
var dbus = {};
var eventsBound = false;

function menu_hook(title, tab) {
	tabtitle[tabtitle.length - 1] = new Array("", "Tailscale");
	tablink[tablink.length - 1] = new Array("", "Module_tailscale.asp");
}

function set_skin() {
	var app = document.getElementById("app");
	if (!app) return;
	var skin = (app.getAttribute("skin") || "").toUpperCase();
	if (skin === "TX") skin = "TS";
	if (skin !== "ROG" && skin !== "TS" && skin !== "TUF" && skin !== "ASUSWRT") {
		try {
			if (typeof rog_support !== "undefined" && rog_support) skin = "ROG";
			else if (typeof isSupport === "function" && isSupport("TUF_UI")) skin = "TUF";
			else if (typeof isSupport === "function" && isSupport("TS_UI")) skin = "TS";
			else skin = "ASUSWRT";
		} catch (e) {
			skin = "ASUSWRT";
		}
	}
	app.setAttribute("skin", skin);
}

function parseRgb(str) {
	if (!str) return null;
	var m = str.match(/rgba?\(\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)(?:\s*,\s*([\d.]+))?\s*\)/i);
	if (!m) return null;
	var a = (typeof m[4] === "undefined") ? 1 : parseFloat(m[4]);
	if (a === 0) return null;
	return [parseInt(m[1], 10), parseInt(m[2], 10), parseInt(m[3], 10)];
}

function applyThemeContrast() {
	try {
		var app = document.getElementById("app");
		if (!app) return;
		if (window.parent && window.parent.webWrapper) {
			app.classList.add("ts-ui-light");
			return;
		}
		var target = document.querySelector("#FormTitle td") || document.body;
		var bg = window.getComputedStyle(target).backgroundColor;
		var rgb = parseRgb(bg) || parseRgb(window.getComputedStyle(document.body).backgroundColor);
		if (rgb) {
			var lum = 0.299 * rgb[0] + 0.587 * rgb[1] + 0.114 * rgb[2];
			if (lum > 155) {
				app.classList.add("ts-ui-light");
			} else {
				app.classList.remove("ts-ui-light");
			}
		}
	} catch (e) {}
}

// Center within the visible part of the plugin panel, excluding the firmware sidebar.
function centerToast() {
	var el = E("ts_toast");
	var panel = E("FormTitle");
	if (!el || el.classList.contains("ts-hidden") || !panel || !panel.getBoundingClientRect) return;
	var rect = panel.getBoundingClientRect();
	var view = window.visualViewport;
	var x = view ? view.offsetLeft : 0;
	var y = view ? view.offsetTop : 0;
	var width = view ? view.width : document.documentElement.clientWidth;
	var height = view ? view.height : document.documentElement.clientHeight;
	var left = Math.max(x, rect.left);
	var right = Math.min(x + width, rect.right);
	var top = Math.max(y, rect.top);
	var bottom = Math.min(y + height, rect.bottom);
	var cx = right > left ? (left + right) / 2 : x + width / 2;
	var cy = bottom > top ? (top + bottom) / 2 : y + height / 2;

	el.style.maxWidth = Math.min(440, Math.max(1, width - 32)) + "px";
	var padX = el.offsetWidth / 2 + 8;
	var padY = el.offsetHeight / 2 + 8;
	el.style.left = Math.max(x + padX, Math.min(cx, x + width - padX)) + "px";
	el.style.top = Math.max(y + padY, Math.min(cy, y + height - padY)) + "px";
}

function showToast(msg, persistent) {
	var el = E("ts_toast");
	var textEl = E("ts_toast_text");
	var spinEl = E("ts_toast_spin");
	if (!el || !textEl) return;
	textEl.textContent = msg;
	if (spinEl) {
		if (persistent) spinEl.classList.remove("ts-hidden");
		else spinEl.classList.add("ts-hidden");
	}
	el.classList.remove("ts-hidden");
	centerToast();
	if (toastTimer) {
		clearTimeout(toastTimer);
		toastTimer = null;
	}
	if (!persistent) {
		toastTimer = setTimeout(function() {
			el.classList.add("ts-hidden");
		}, 3000);
	}
}

function hideToast() {
	var el = E("ts_toast");
	if (toastTimer) {
		clearTimeout(toastTimer);
		toastTimer = null;
	}
	if (el) el.classList.add("ts-hidden");
}

function centerModalToMain(modalId) {
	try {
		var mask = E(modalId);
		if (!mask) return;
		var box = mask.querySelector(".ts-modal");
		var ft = E("FormTitle");
		if (!box || !ft) return;
		var rect = ft.getBoundingClientRect();
		var vw = window.innerWidth || document.documentElement.clientWidth || 0;
		if (rect.width > 0 && vw > 960) {
			var targetCenter = rect.left + rect.width / 2;
			var shift = Math.round(targetCenter - vw / 2);
			var maxShift = Math.max(0, Math.floor((vw - box.offsetWidth) / 2) - 16);
			if (shift > maxShift) shift = maxShift;
			if (shift < -maxShift) shift = -maxShift;
			box.style.transform = "translateX(" + shift + "px)";
		} else {
			box.style.transform = "";
		}
	} catch (e) {}
}

function recenterVisibleModals() {
	var ids = ["ts_log_modal", "ts_cmd_modal", "ts_help_modal"];
	for (var i = 0; i < ids.length; i++) {
		var m = E(ids[i]);
		if (m && !m.classList.contains("ts-hidden")) {
			centerModalToMain(ids[i]);
		}
	}
}

function syncMeshMotion() {
	E("ts_hero").classList.toggle("ts-motion-paused", document.hidden);
}

// Keep controls mounted so that changing tabs never applies or discards edits.
function bindSettingsTabs() {
	var tabs = E("ts_settings_tabs").querySelectorAll('[role="tab"]');

	function selectTab(tab) {
		for (var i = 0; i < tabs.length; i++) {
			var item = tabs[i];
			var active = item === tab;
			var note = item.getAttribute("data-note");
			item.setAttribute("aria-selected", String(active));
			item.tabIndex = active ? 0 : -1;
			visible(item.getAttribute("aria-controls"), active);
			if (note) visible(note, active);
		}
		if (window.tsMonitor) window.tsMonitor(tab.id === "ts_monitor_tab");
		else if (tab.id === "ts_monitor_tab") E("tsmon-prompt").textContent = "观测组件加载失败，请刷新页面。";
		if (customEditing && !E("tailscale_main").classList.contains("ts-hidden")) resizeCustomInput();
	}

	function onKey(event) {
		var i = Array.prototype.indexOf.call(tabs, this);
		switch (event.key) {
			case "ArrowLeft": i = (i + tabs.length - 1) % tabs.length; break;
			case "ArrowRight": i = (i + 1) % tabs.length; break;
			case "Home": i = 0; break;
			case "End": i = tabs.length - 1; break;
			default: return;
		}
		event.preventDefault();
		selectTab(tabs[i]);
		tabs[i].focus();
	}

	for (var i = 0; i < tabs.length; i++) {
		tabs[i].onclick = function() { selectTab(this); };
		tabs[i].onkeydown = onKey;
	}
}

function init() {
	syncMeshMotion();
	document.addEventListener("visibilitychange", syncMeshMotion);
	set_skin();
	show_menu(menu_hook);
	setTimeout(applyThemeContrast, 60);
	bindSettingsTabs();
	register_event();
	get_dbus_data();
}

function get_dbus_data() {
	$.ajax({
		type: "GET",
		url: "/_api/tailscale_",
		dataType: "json",
		cache: false,
		success: function(data) {
			dbus = (data && data.result && data.result[0]) ? data.result[0] : {};
			conf2obj();
			updateRunningControls();
			if (dbus.tailscale_enable === "1") {
				requestSnat("snat_status");
			} else {
				snatState = {
					on: (dbus.tailscale_snat_pending || dbus.tailscale_snat) === "1",
					forced: false
				};
				renderSnat();
			}
			getStatusSnapshot();
		},
		error: function() {
			showStatusFailure();
			showToast("读取 Tailscale 配置失败，请刷新重试。");
		}
	});
}

function conf2obj() {
	E("tailscale_mem_mode").value = /^(standard|low|tiny)$/.test(dbus.tailscale_mem_mode) ? dbus.tailscale_mem_mode : "auto";
	for (var i = 0; i < params_chk.length; i++) {
		if (typeof dbus[params_chk[i]] !== "undefined" && dbus[params_chk[i]] !== "") {
			E(params_chk[i]).checked = dbus[params_chk[i]] != "0";
		}
	}
	E("tailscale_lan_label").textContent = dbus.tailscale_lan_cidr || "待获取";
	setCustomList(dbus.tailscale_custom_prefixes || "");
	if (dbus.tailscale_version) {
		E("ts_plugin_ver_badge").textContent = "插件 v" + dbus.tailscale_version;
		legacyBackend = /^2\.0\.(?:[0-9]|1[0-8])(?:$|[-.])/.test(dbus.tailscale_version);
	}
}

function updateRunningControls() {
	showRestartButton("tailscale_jion_btn", dbus.tailscale_enable === "1");
	updateCustomEditor();
	updateActionLocks();
}

function showRestartButton(id, show) {
	visible(id, show);
	visible(id + "_guard", show);
}

function updateActionLocks() {
	var busy = livePending || snatPending || submittingSettings;
	var locked = busy || customEditing;
	var note = E("ts_live_note");
	var tip = E("ts_lock_tip");
	var done = E("ts_custom_apply_btn").textContent;
	var running = dbus.tailscale_enable === "1";
	var message = busy ? "正在处理设置，请稍候。" :
		"正在编辑自定义网段，请先在「网络配置」里点击「" + done + "」或「取消」。";
	if (!locked || tip.textContent !== message) tip.hidden = true;
	tip.textContent = locked ? message : "";
	note.classList.toggle("is-locked", customEditing);
	note.textContent = customEditing ? message :
		(running ? "切换开关立即生效" : "当前未启用，配置将在启动时应用");

	["tailscale_enable", "tailscale_jion_btn", "ts_mem_apply_btn", "tailscale_custom_routes"].forEach(function(id) {
		E(id).disabled = locked;
		E(id + "_guard").classList.toggle("is-locked", locked);
	});
}

function bindLockTips() {
	var tip = E("ts_lock_tip");
	var timer;
	function hide() {
		clearTimeout(timer);
		tip.hidden = true;
	}
	function show(event) {
		if (!tip.textContent) return;
		clearTimeout(timer);
		var rect = this.getBoundingClientRect();
		tip.hidden = false;
		var x = Math.max(10, Math.min(rect.right - tip.offsetWidth, window.innerWidth - tip.offsetWidth - 10));
		var y = rect.bottom + 7;
		if (y + tip.offsetHeight > window.innerHeight - 10) y = rect.top - tip.offsetHeight - 7;
		tip.style.left = x + "px";
		tip.style.top = Math.max(10, y) + "px";
		if (event.type === "click") timer = setTimeout(hide, 3500);
	}
	$(".ts-lock-help").on("mouseenter focus click", show).on("mouseleave blur", hide)
		.on("keydown", function(event) { if (event.keyCode === 27) hide(); });
	$(window).on("scroll resize", hide);
}

// Keep the confirmed list separate from the text being edited and from saved settings.
function setCustomList(csv) {
	customList = csv;
	var items = csv ? csv.split(",") : [];
	E("tailscale_custom_prefixes").value = items.join("; ");
	E("ts_route_empty").textContent = "＋ 添加网段";
	E("ts_route_first").textContent = items[0] || "";
	E("ts_route_count").textContent = items.length > 1 ? "+" + (items.length - 1) : "";
	E("ts_route_preview").textContent = items.join("\n");
	visible("ts_route_empty", !csv);
	visible("ts_route_first", !!csv);
	visible("ts_route_pencil", !!csv);
	visible("ts_route_count", items.length > 1);
	var button = E("ts_custom_edit_btn");
	button.setAttribute("aria-label", csv ? "编辑自定义网段，" + items.join("，") : "添加自定义网段");
	button.disabled = false;
	updateCustomEditor();
}

function updateCustomEditor() {
	var running = dbus.tailscale_enable === "1";
	var enabled = E("tailscale_custom_routes").checked;
	E("ts_custom_apply_btn").textContent = running && enabled ? "应用" : "完成";
	var pending = customList !== (dbus.tailscale_custom_prefixes || "");
	visible("ts_custom_pending", !customEditing && pending);
	if (pending) {
		E("ts_custom_pending").textContent = running
			? "修改仅在本页暂存，开启自定义网段后保存。"
			: "修改仅在本页暂存，启动插件后保存。";
	}
}

function resizeCustomInput() {
	var field = E("tailscale_custom_prefixes");
	field.style.height = "auto";
	field.style.height = Math.min(150, Math.max(38, field.scrollHeight + 2)) + "px";
}

function toggleCustomEditor(open) {
	if (livePending || snatPending || submittingSettings) return;
	customEditing = open;
	var field = E("tailscale_custom_prefixes");
	var button = E("ts_custom_edit_btn");
	field.value = customList.split(",").join("; ");
	button.setAttribute("aria-expanded", String(open));
	visible("ts_custom_editor", open);
	renderSnat();
	if (open) {
		resizeCustomInput();
		field.focus();
		field.select();
	} else {
		button.focus();
	}
	E("ts-route-custom-tip").hidden = true;
}

function snatForced() {
	return !!(snatState && snatState.forced);
}

function renderSnat(requested) {
	var forced = snatForced();
	var checkbox = E("tailscale_snat");
	checkbox.checked = forced || (typeof requested === "boolean" ? requested : !!(snatState && snatState.on));
	var busy = snatPending || livePending;
	checkbox.disabled = !snatState || busy || forced;
	Object.keys(liveSwitches).forEach(function(key) {
		if (key !== "tailscale_custom_routes") E(key).disabled = busy;
	});
	E("tailscale_custom_prefixes").disabled = busy;
	E("ts_custom_edit_btn").disabled = busy;
	E("ts_custom_cancel_btn").disabled = busy;
	E("ts_custom_apply_btn").disabled = busy;

	var forcedBadge = E("ts_snat_forced_badge");
	if (forcedBadge) {
		if (forced) forcedBadge.classList.remove("ts-hidden");
		else forcedBadge.classList.add("ts-hidden");
	}
	updateCustomEditor();
	updateActionLocks();
}

function requestSnat(action) {
	var changing = action !== "snat_status";
	var enable = action === "snat_on";
	if (livePending || snatPending || (changing && (!snatState || snatForced()))) return;
	snatPending = true;
	if (changing) {
		renderSnat(enable);
		showToast(enable ? "SNAT 开启中…" : "SNAT 关闭中…", true);
	} else {
		renderSnat();
	}
	function failed(message) {
		snatPending = false;
		snatState = null;
		renderSnat();
		showToast(message);
		if (changing) requestSnat("snat_status");
	}
	$.ajax({
		type: "POST",
		url: "/_api/",
		dataType: "json",
		timeout: 12000,
		data: JSON.stringify({
			id: Math.floor(Math.random() * 100000000),
			method: "tailscale_config.sh",
			params: [action],
			fields: {}
		})
	}).done(function(response) {
		var result = response && response.result;
		var match = /^(ready|saved):([01]):([01])$/.exec(result);
		if (!match) {
			failed(result === "busy" ? "插件正忙，请稍后再试。" : "无法确认 SNAT 状态，请刷新页面重试。");
			return;
		}
		snatState = { on: match[2] === "1", forced: match[3] === "1" };
		if (changing) {
			if (snatState.on === enable) {
				window.location.reload();
				return;
			}
			showToast(snatState.forced ? "出口节点缺少系统 IPv4 WAN NAT，SNAT 保持开启。" : "SNAT 设置未生效，请重试。");
		}
		snatPending = false;
		renderSnat();
	}).fail(function() {
		failed("未能读取操作结果，请刷新页面重试。");
	});
}

function customRouteArgument() {
	var text = E("tailscale_custom_prefixes").value.trim();
	if (!text) return "list_";
	var items = text.split(/[;；\r\n]/).map(function(item) { return item.trim(); }).filter(Boolean);
	if (!items.length) return null;
	if (items.some(function(item) { return !/^[0-9a-fA-F:.\/]+$/.test(item); })) return null;
	return "list_" + items.join(",");
}

function routeFormatMessage() {
	showToast("请输入有效的 IP 或 CIDR，多个条目用英文分号分隔；默认路由请使用互联网出口开关。");
}

function routeRejectMessage(result) {
	var prefix = "route_rejected:";
	if (typeof result !== "string" || result.indexOf(prefix) !== 0) return "";
	return result.slice(prefix.length);
}

function finishCustomEdit() {
	if (!customEditing || livePending || snatPending) return;
	var box = E("tailscale_custom_routes");
	var arg = customRouteArgument();
	if (!arg || (box.checked && arg === "list_")) {
		if (arg) showToast("请至少保留一个网段，或取消编辑后关闭自定义网段宣告。");
		else routeFormatMessage();
		return;
	}
	if (arg === "list_" + customList) {
		toggleCustomEditor(false);
	} else if (box.checked && dbus.tailscale_enable === "1") {
		changeLiveSetting(box, "custom_routes", "自定义网段宣告", true);
	} else {
		validateCustomRoutes(arg, function(csv) {
			setCustomList(csv);
			toggleCustomEditor(false);
		});
	}
}

function changeLiveSetting(checkbox, name, label, editing) {
	if (dbus.tailscale_enable !== "1" || livePending || snatPending) return;
	var enabled = checkbox.checked;
	var key = checkbox.id;
	var value = enabled ? "1" : "0";
	var previous = editing ? enabled : !enabled;
	var args = [name + (enabled ? "_on" : "_off")];
	if (name === "custom_routes" && enabled) {
		var arg = customRouteArgument();
		if (!arg || arg === "list_") {
			checkbox.checked = previous;
			updateCustomEditor();
			routeFormatMessage();
			return;
		}
		args.push(arg);
	}
	var verb = enabled ? "开启" : "关闭";
	livePending = true;
	renderSnat();
	showToast(label + (editing ? "更新" : verb) + "中…", true);

	function finish(message) {
		livePending = false;
		renderSnat();
		showToast(message);
	}
	function failed(result) {
		checkbox.checked = previous;
		var message = routeRejectMessage(result) || (
			result === "busy" ? "插件正忙，请稍后重试。" :
			result === "stopped" ? "插件已停止，请刷新页面。" :
			result === "invalid_routes" ? "网段无效，或包含 /0 默认路由，请检查 IP 和掩码。" :
			result === "no_lan" ? "无法识别本机局域网网段，请检查 LAN 配置。" :
			result === "unsupported" ? "当前内核未提供 src_valid_mark。" :
			name === "relay" ? "Peer Relay 切换失败，请检查 UDP 40000 是否被占用及插件日志。" :
			label + "切换失败，请刷新确认。"
		);
		$.ajax({
			url: "/_api/tailscale_",
			dataType: "json",
			timeout: 4000,
			cache: false
		}).done(function(data) {
			var saved = data && data.result && data.result[0];
			if (saved) {
				dbus[key] = saved[key];
				checkbox.checked = (name === "compat" || name === "ipv4" || name === "ipv6") ? saved[key] !== "0" : saved[key] === "1";
			}
		}).always(function() {
			finish(message);
			if (name === "exit" && result !== "stopped") requestSnat("snat_status");
		});
	}

	$.ajax({
		type: "POST",
		url: "/_api/",
		dataType: "json",
		timeout: 12000,
		data: JSON.stringify({
			id: Math.floor(Math.random() * 100000000),
			method: "tailscale_config.sh",
			params: args,
			fields: {}
		})
	}).done(function(response) {
		var result = response && response.result;
		var match = /^exit:([01]):([01]):([01])$/.exec(result);
		var custom = name === "custom_routes" && /^custom_routes:([01]):([0-9a-fA-F:,./]*)$/.exec(result);
		var ok = name === "custom_routes" ? (custom && custom[1] === value) :
			name === "exit" ? (match && match[1] === value) : (result === name + ":" + value);
		if (!ok) {
			failed(result);
			return;
		}
		dbus[key] = value;
		if (custom) {
			dbus.tailscale_custom_prefixes = custom[2];
			setCustomList(custom[2]);
		}
		var message = label + "已" + (editing ? "更新" : verb);
		if (name === "exit") {
			snatState = { on: match[2] === "1", forced: match[3] === "1" };
			if (snatState.forced) message += "，已强制开启 SNAT";
		} else if (name === "compat") {
			var markVal = enabled ? "0" : "1";
			E("tailscale_mark_actual").textContent = markVal;
		}
		finish(message + "。");
		if (editing) toggleCustomEditor(false);
	}).fail(function() {
		failed();
	});
}

function bindRouteTips() {
	var boxes = $(".ts-route-box[data-route-tip]");
	function hide() { $(".ts-route-tip:not(#ts_lock_tip)").prop("hidden", true); }
	function show(event) {
		var tipId = this.getAttribute("data-route-tip");
		var tip = E(tipId);
		if (!tip) return;
		if (tipId === "ts-route-custom-tip") {
			if (customEditing) return hide();
			var preview = customList && E("ts_custom_edit_btn").contains(event.target);
			visible("ts_route_preview", !!preview);
			visible("ts_route_guide", !preview);
		}
		var keyboard = event.type === "focusin";
		var rect = this.getBoundingClientRect();
		var x = keyboard ? rect.left : event.clientX;
		var y = keyboard ? rect.bottom : event.clientY;
		if (tip.hidden) {
			hide();
			tip.hidden = false;
		}
		tip.style.left = Math.max(10, Math.min(x + 14, window.innerWidth - tip.offsetWidth - 12)) + "px";
		tip.style.top = Math.max(10, Math.min(y + (keyboard ? 6 : 18), window.innerHeight - tip.offsetHeight - 12)) + "px";
	}
	boxes.on("mouseenter mousemove focusin", show).on("mouseleave focusout", hide);
	boxes.on("keydown", function(e) { if (e.key === "Escape" || e.keyCode === 27) hide(); });
	$(window).on("scroll resize", hide);
}

function register_event() {
	if (eventsBound) return;
	eventsBound = true;

	E("tailscale_mem_mode").onchange = function() {
		renderMemory(memorySample);
	};
	bindRouteTips();
	bindLockTips();

	Object.keys(liveSwitches).forEach(function(key) {
		$("#" + key).on("change", function() {
			if (key === "tailscale_custom_routes") {
				if (this.checked && !customList) {
					this.checked = false;
					toggleCustomEditor(true);
					showToast("请先填写网段，完成后再开启宣告。");
					return;
				}
				updateCustomEditor();
			}
			changeLiveSetting(this, liveSwitches[key][0], liveSwitches[key][1]);
		});
	});

	E("ts_custom_edit_btn").onclick = function() {
		if (customEditing) E("tailscale_custom_prefixes").focus();
		else toggleCustomEditor(true);
	};
	E("ts_custom_cancel_btn").onclick = function() { toggleCustomEditor(false); };
	E("ts_custom_apply_btn").onclick = finishCustomEdit;
	E("tailscale_custom_prefixes").oninput = resizeCustomInput;
	E("ts_custom_editor").onkeydown = function(event) {
		if (event.isComposing || event.keyCode === 229) return;
		if (event.key === "Escape" || event.keyCode === 27) {
			event.preventDefault();
			event.stopPropagation();
			toggleCustomEditor(false);
		} else if (event.target === E("tailscale_custom_prefixes") &&
			(event.key === "Enter" || event.keyCode === 13) && !event.shiftKey) {
			event.preventDefault();
			finishCustomEdit();
		}
	};

	$("#tailscale_snat").on("change", function() {
		if (dbus.tailscale_enable === "1") {
			requestSnat(this.checked ? "snat_on" : "snat_off");
		}
	});

	$("#tailscale_enable").on("change", function() {
		save();
	});

	$("#log_content").on("keydown", function(event) {
		if (event.altKey || event.ctrlKey || event.metaKey || event.shiftKey) return;
		if (event.key !== "PageUp" && event.key !== "PageDown") return;
		event.preventDefault();
		this.scrollTop += (event.key === "PageUp" ? -1 : 1) * this.clientHeight;
	});

	$("#ts_log_modal").on("click", function(event) {
		if (refreshAfterLog) {
			clearTimeout(logTimer);
			E("ok_button1").textContent = "手动关闭";
		}
		if (event.target === this) {
			hideWBLoadingBar();
		}
	});

	$("#ts_cmd_modal").on("click", function(event) {
		if (event.target === this) closeCmdModal();
	});

	$("#ts_help_modal").on("click", function(event) {
		if (event.target === this) closeHelpModal();
	});

	$(document).on("keydown", function(event) {
		if (event.key === "Escape" || event.keyCode === 27) {
			if (!E("ts_help_modal").classList.contains("ts-hidden")) closeHelpModal();
			else if (!E("ts_cmd_modal").classList.contains("ts-hidden")) closeCmdModal();
			else if (!E("ts_log_modal").classList.contains("ts-hidden")) hideWBLoadingBar();
		}
	});

	$(window).on("resize", recenterVisibleModals);
	$(window).on("scroll resize", centerToast);
	if (window.visualViewport) $(window.visualViewport).on("scroll resize", centerToast);
	if (window.ResizeObserver) new ResizeObserver(centerToast).observe(E("FormTitle"));
}

function formatTrafficBytes(bytes) {
	var value = Number(bytes);
	if (isNaN(value) || value < 0) return "0 B";
	var units = ["B", "KiB", "MiB", "GiB", "TiB", "PiB"];
	var i = 0;
	while (value >= 1024 && i < units.length - 1) {
		value /= 1024;
		i++;
	}
	return (i ? value.toFixed(1) : value) + " " + units[i];
}

var lastStatusAt = 0;
var legacyBackend = false;

function visible(id, show) {
	E(id).classList.toggle("ts-hidden", !show);
}

function renderMemory(m, running) {
	// Keep the panel in place across startup, failed polls and older backends.
	if (typeof running === "boolean") memoryRunning = running;
	memorySample = m && typeof m.total === "number" && m.total > 0 ? m : null;
	E("tailscale_mem_mode").disabled = !memorySample;
	if (!memorySample) {
		showRestartButton("ts_mem_apply_btn", false);
		E("ts-mem-current").textContent = legacyBackend ? "当前版本不支持" : "暂时无法读取内存数据";
		E("ts-mem-note").textContent = legacyBackend
			? "请升级到插件 2.0.19 或更高版本后使用。"
			: "等待内存数据恢复，暂不能调整模式。";
		["ts-mem-total", "ts-mem-free", "ts-mem-rss", "ts-mem-peak"].forEach(function(id) {
			E(id).textContent = "—";
		});
		return;
	}

	var profiles = {
		standard: "标准模式 · Go 默认值",
		balanced: "均衡模式 · 软目标 96 MiB",
		low: "低内存模式 · 软目标 64 MiB",
		tiny: "极低内存模式 · 软目标 48 MiB"
	};
	var requested = E("tailscale_mem_mode").value;
	var next = requested === "auto" ? m.auto : requested;
	var active = m.active;
	var needRestart = dbus.tailscale_enable === "1" &&
		(requested !== (dbus.tailscale_mem_mode || "auto") || !!(active && next && next !== active));
	var note = profiles[next] || "等待检测";
	if (dbus.tailscale_enable !== "1") note = "下次启动使用" + note;
	else if (needRestart) note += "，重启插件后生效";
	else if (active && profiles[active]) note = "已采用" + profiles[active];
	else note = "启动后使用" + note;
	E("ts-mem-note").textContent = note;
	showRestartButton("ts_mem_apply_btn", needRestart);

	var cap = typeof m.logKiB === "number" ? (m.logKiB === 1024 ? "1 MiB" : m.logKiB + " KiB") : "—";
	E("ts-mem-current").textContent = (needRestart && profiles[active] ? "当前为" + profiles[active].split(" · ")[0] + " · " : "") + "日志上限 " + cap;

	function mib(kib, min) {
		return typeof kib === "number" && kib >= min ? (kib / 1024).toFixed(1) + " MiB" : "—";
	}
	E("ts-mem-total").textContent = mib(m.total, 1);
	E("ts-mem-free").textContent = mib(m.available, 0);
	E("ts-mem-rss").textContent = memoryRunning ? mib(m.rss, 1) : "未运行";
	E("ts-mem-peak").textContent = memoryRunning ? mib(m.peak, 1) : "未运行";
}

function copyTailnetIP() {
	var button = E("ts_ip_btn");
	var ip = button.textContent;
	if (!ip) return;
	function done() { showToast("已复制 " + ip); }
	function fallback() {
		var input = document.createElement("textarea");
		input.value = ip;
		input.style.cssText = "position:fixed;left:-9999px;top:0";
		document.body.appendChild(input);
		var ok = false;
		try {
			input.select();
			ok = document.execCommand("copy");
		} catch (e) {}
		document.body.removeChild(input);
		button.focus();
		if (ok) done();
		else showToast("请手动复制地址 " + ip);
	}
	if (navigator.clipboard && navigator.clipboard.writeText) {
		navigator.clipboard.writeText(ip).then(done, fallback);
	} else fallback();
}

function setConnection(label, kind, detail, ip) {
	E("ts_hero").classList.toggle("is-connected", kind === "running" && !!ip);
	E("ts_status_pill").className = "ts-status-pill" + (kind ? " is-" + kind : "");
	E("ts_status_dot").className = "ts-dot" + (kind ? " " + kind : "");
	E("ts_status_pill_text").textContent = label;
	E("tailscale_status").textContent = detail || "";
	visible("tailscale_status", !!detail);
	E("ts_ip_btn").textContent = ip || "";
	visible("ts_ip_btn", !!ip);
}

function showStatusFailure() {
	var detail = "暂时无法获取运行状态";
	if (lastStatusAt) {
		var updated = new Date(lastStatusAt);
		detail = "上次更新于 " + updated.toTimeString().slice(0, 8);
	}
	setConnection(lastStatusAt ? "状态过期" : "读取失败", "warn", detail);
	E("ts_auth_action").textContent = "";
	visible("ts_auth_action", false);
	visible("ts_traffic", false);
	visible("tailscale_tcnets", false);
	visible("ts_core_ver_badge", false);
	E("tailscale_mark_actual").textContent = "未知";
	E("tailscale_status_btn").disabled = true;
	renderMemory(null);
}

function renderStatusSnapshot(sample) {
	if (!sample || typeof sample.pid !== "string" || !/^(?:[1-9]\d*(?: [1-9]\d*)*)?$/.test(sample.pid) ||
		typeof sample.state !== "string" || !Array.isArray(sample.interfaces)) {
		throw new Error("Invalid Tailscale snapshot");
	}
	var running = !!sample.pid;
	var connected = running && sample.state === "Running";
	var interfaces = connected ? sample.interfaces.filter(function(item) { return item && item.name; }) : [];
	var main = interfaces[0];
	for (var i = 0; i < interfaces.length; i++) {
		if (interfaces[i].name === "tailscale0") main = interfaces[i];
	}
	if (Object.prototype.hasOwnProperty.call(sample, "memory")) legacyBackend = false;
	else if (!dbus.tailscale_version) legacyBackend = true;
	renderMemory(sample.memory, running);
	visible("ts_core_ver_badge", running && !!sample.version);
	E("ts_core_ver_badge").textContent = sample.version ? "核心 " + sample.version : "";
	E("tailscale_mark_actual").textContent = /^(0|1)$/.test(sample.mark) ? sample.mark : "未知";
	E("tailscale_status_btn").disabled = !running;

	if (!running) {
		if (dbus.tailscale_enable === "1") setConnection("未运行", "warn", "已启用，但未检测到核心进程");
		else setConnection("已停用", "", "启用后连接 Tailnet");
	} else if (connected) {
		var ip = main && main.ip && main.ip !== "-" ? main.ip : "";
		setConnection("已连接", "running", ip ? "" : "已接入 Tailnet，等待获取地址", ip);
	} else {
		switch (sample.state) {
		case "Stopped": setConnection("已断开", "warn", "进程运行中，尚未接入 Tailnet"); break;
		case "Starting": case "NoState": setConnection("连接中", "pending", "正在接入 Tailnet…"); break;
		case "NeedsLogin": setConnection("待授权", "warn", "请完成登录授权"); break;
		case "NeedsMachineAuth": setConnection("待批准", "warn", "请在管理控制台批准此设备"); break;
		default: setConnection("状态未知", "warn", "进程运行中，未能确认连接状态");
		}
	}
	visible("ts_traffic", !!main);
	if (main) {
		E("ts_rx").textContent = /^\d+$/.test(main.rx) ? formatTrafficBytes(main.rx) : "—";
		E("ts_tx").textContent = /^\d+$/.test(main.tx) ? formatTrafficBytes(main.tx) : "—";
		E("ts_iface_meta").textContent = main.name + "　·　PID " + sample.pid;
	}
	lastStatusAt = Date.now();

	var authWrap = E("ts_auth_action");
	authWrap.innerHTML = "";
	if (running && sample.state === "NeedsLogin" && /^https:\/\//i.test(sample.authURL)) {
		var link = document.createElement("a");
		link.href = sample.authURL;
		link.target = "_blank";
		link.rel = "noopener noreferrer";
		link.className = "ts-btn ts-btn-primary ts-btn-sm";
		link.textContent = "打开授权页面 ↗";
		authWrap.appendChild(link);
		authWrap.classList.remove("ts-hidden");
	} else {
		authWrap.classList.add("ts-hidden");
	}

	var card = E("tailscale_tcnets");
	var tbody = E("tailscale_tcnets_tbody");
	var countBadge = E("ts_iface_count");
	if (interfaces.length > 1) {
		card.classList.remove("ts-hidden");
		if (countBadge) countBadge.textContent = interfaces.length + " 个接口";
		tbody.innerHTML = "";
		for (var i = 0; i < interfaces.length; i++) {
			var item = interfaces[i];
			var tr = document.createElement("tr");
			var tdName = document.createElement("td");
			tdName.className = "ts-mono";
			tdName.textContent = item.name || "—";
			var tdIp = document.createElement("td");
			tdIp.className = "ts-mono";
			tdIp.textContent = item.ip || "—";
			var tdRx = document.createElement("td");
			tdRx.className = "ts-mono";
			tdRx.textContent = formatTrafficBytes(item.rx);
			var tdTx = document.createElement("td");
			tdTx.className = "ts-mono";
			tdTx.textContent = formatTrafficBytes(item.tx);
			tr.appendChild(tdName);
			tr.appendChild(tdIp);
			tr.appendChild(tdRx);
			tr.appendChild(tdTx);
			tbody.appendChild(tr);
		}
	} else {
		card.classList.add("ts-hidden");
	}
}

function getStatusSnapshot() {
	if (statusPollTimer) {
		clearTimeout(statusPollTimer);
		statusPollTimer = null;
	}
	var retry = 15000;
	$.ajax({
		type: "POST",
		url: "/_api/",
		dataType: "json",
		timeout: 8000,
		data: JSON.stringify({
			id: Math.floor(Math.random() * 99999999) + 1,
			method: "tailscale_fettle.sh",
			params: ["snapshot"],
			fields: ""
		}),
		success: function(response) {
			try {
				var sample = JSON.parse(Base64.decode(response.result));
				renderStatusSnapshot(sample);
				if (memorySample || legacyBackend) retry = 5000;
			} catch (err) {
				showStatusFailure();
			}
		},
		error: showStatusFailure,
		complete: function() {
			if (dbus.tailscale_enable === "1" || retry !== 5000) {
				statusPollTimer = setTimeout(getStatusSnapshot, retry);
			}
		}
	});
}

function save() {
	if (livePending || snatPending || submittingSettings || customEditing) return;
	if (dbus.tailscale_enable === "1") {
		submitSettings();
		return;
	}
	var arg = customRouteArgument();
	if (!E("tailscale_custom_routes").checked && arg === "list_" + (dbus.tailscale_custom_prefixes || "")) {
		submitSettings();
		return;
	}
	if (!arg || (E("tailscale_custom_routes").checked && arg === "list_")) {
		E("tailscale_enable").checked = false;
		routeFormatMessage();
		return;
	}
	validateCustomRoutes(arg, submitSettings, function() {
		E("tailscale_enable").checked = false;
	});
}

function validateCustomRoutes(arg, onValid, onError) {
	var compareLan = E("tailscale_advertise_routes").checked && E("tailscale_custom_routes").checked;
	livePending = true;
	renderSnat();
	showToast("正在校验自定义网段…", true);
	$.ajax({
		type: "POST",
		url: "/_api/",
		dataType: "json",
		timeout: 8000,
		data: JSON.stringify({
			id: Math.floor(Math.random() * 99999999) + 1,
			method: "tailscale_config.sh",
			params: ["route_validate", arg, compareLan ? "1" : "0"],
			fields: {}
		})
	}).done(function(reply) {
		livePending = false;
		renderSnat();
		hideToast();
		var valid = reply && /^routes:([0-9a-fA-F:,./]*)$/.exec(reply.result);
		if (valid) {
			onValid(valid[1]);
		} else {
			if (onError) onError();
			var reason = routeRejectMessage(reply && reply.result);
			if (reason) showToast(reason);
			else routeFormatMessage();
		}
	}).fail(function() {
		livePending = false;
		renderSnat();
		if (onError) onError();
		showToast("无法校验自定义网段，请重试。");
	});
}

function submitSettings(customPrefixes) {
	var dbus_new = {};
	if (memorySample && (dbus.tailscale_enable !== "1" || E("tailscale_mem_mode").value !== (dbus.tailscale_mem_mode || "auto"))) {
		dbus_new.tailscale_mem_mode = E("tailscale_mem_mode").value;
	}
	if (typeof customPrefixes === "string") {
		dbus_new.tailscale_custom_prefixes = customPrefixes;
	}
	for (var i = 0; i < params_chk.length; i++) {
		var key = params_chk[i];
		if (dbus.tailscale_enable === "1" && liveSwitches[key]) continue;
		dbus_new[key] = E(key).checked ? '1' : '0';
	}
	if (dbus.tailscale_enable !== "1" && dbus_new.tailscale_enable === "1" &&
		snatState && E("tailscale_snat").checked !== snatState.on) {
		dbus_new.tailscale_snat_pending = E("tailscale_snat").checked ? "1" : "0";
	}

	submittingSettings = true;
	updateActionLocks();
	var id = parseInt(Math.random() * 100000000, 10);
	var postData = {
		"id": id,
		"method": "tailscale_config.sh",
		"params": ["web_submit"],
		"fields": dbus_new
	};
	$.ajax({
		type: "POST",
		url: "/_api/",
		data: JSON.stringify(postData),
		dataType: "json",
		success: function(response) {
			submittingSettings = false;
			updateActionLocks();
			if (response && response.result == id) {
				get_log();
			} else {
				showToast("提交失败，请重试。");
			}
		},
		error: function() {
			submittingSettings = false;
			updateActionLocks();
			showToast("提交请求失败，请检查网络连接。");
		}
	});
}

function stopLogUpdates() {
	if (logTimer) {
		clearTimeout(logTimer);
		logTimer = null;
	}
	if (logRequest) {
		try { logRequest.abort(); } catch (e) {}
		logRequest = null;
	}
}

function hideWBLoadingBar() {
	stopLogUpdates();
	E("ts_log_modal").classList.add("ts-hidden");
	if (refreshAfterLog) {
		refreshAfterLog = false;
		refreshpage();
	}
}

function countDownLog(seconds) {
	if (seconds === 0) {
		hideWBLoadingBar();
		return;
	}
	E("ok_button1").textContent = "自动关闭（" + seconds + "）";
	logTimer = setTimeout(function() { countDownLog(seconds - 1); }, 1000);
}

function refreshCurrentLog() {
	get_log(currentLogFlag || 1);
}

function get_log(flag) {
	stopLogUpdates();
	refreshAfterLog = false;
	currentLogFlag = flag || 0;

	var titleEl = E("loading_block_title");
	var badgeEl = E("ts_log_status_badge");
	var noteEl = E("ts_log_modal_note");
	var refreshBtn = E("ts_log_refresh_btn");
	var area = E("log_content");

	E("ok_button1").textContent = "关闭";
	area.value = "正在读取日志…";

	if (flag === 2) {
		titleEl.textContent = "Tailscaled 核心日志";
		noteEl.textContent = "显示最近 250 行（最多 24 KiB）核心运行输出";
		badgeEl.textContent = "读取中";
		badgeEl.className = "ts-badge ts-badge-warn";
		refreshBtn.classList.remove("ts-hidden");
	} else if (flag === 1) {
		titleEl.textContent = "Tailscale 插件日志";
		noteEl.textContent = "显示插件启停与配置操作记录（/_temp/tailscale_log.txt）";
		badgeEl.textContent = "查看中";
		badgeEl.className = "ts-badge ts-badge-neutral";
		refreshBtn.classList.remove("ts-hidden");
	} else {
		titleEl.textContent = "Tailscale 执行日志";
		noteEl.textContent = "实时显示插件启停与配置应用输出，完成后将自动刷新页面（点击窗口任意处可取消自动关闭）";
		badgeEl.textContent = "执行中…";
		badgeEl.className = "ts-badge ts-badge-warn";
		refreshBtn.classList.add("ts-hidden");
	}

	E("ts_log_modal").classList.remove("ts-hidden");
	centerModalToMain("ts_log_modal");
	E("ok_button1").focus();

	function readLog() {
		if (flag === 2 && !legacyBackend) {
			logRequest = $.ajax({
				type: "POST",
				url: "/_api/",
				dataType: "json",
				timeout: 8000,
				data: JSON.stringify({
					id: Math.floor(Math.random() * 99999999) + 1,
					method: "tailscale_fettle.sh",
					params: ["core_log"],
					fields: ""
				}),
				success: function(reply) {
					try {
						if (!reply || typeof reply.result !== "string" || reply.result.indexOf("log:") !== 0) throw new Error();
						var data = reply.result.slice(4);
						var log = window.TextDecoder
							? new TextDecoder().decode(Uint8Array.from(atob(data), function(c) { return c.charCodeAt(0); }))
							: Base64.decode(data);
						area.value = log || "暂无日志信息。";
						area.scrollTop = area.scrollHeight;
						badgeEl.textContent = "已加载";
						badgeEl.className = "ts-badge ts-badge-ok";
					} catch (e) {
						area.value = "读取核心日志失败，请重试。";
						badgeEl.textContent = "读取失败";
						badgeEl.className = "ts-badge ts-badge-err";
					}
				},
				error: function(xhr, status) {
					if (status !== "abort") {
						area.value = "读取核心日志失败，请重试。";
						badgeEl.textContent = "读取失败";
						badgeEl.className = "ts-badge ts-badge-err";
					}
				}
			});
			return;
		}

		logRequest = $.ajax({
			url: flag === 2 ? "/_temp/tailscaled_log.txt" : "/_temp/tailscale_log.txt",
			type: "GET",
			cache: false,
			dataType: "text",
			timeout: 8000,
			success: function(response) {
				if (flag === 2) {
					var tail = response.slice(-24576).replace(/\n$/, "").split("\n").slice(-250).join("\n");
					area.value = tail || "暂无日志信息。";
					area.scrollTop = area.scrollHeight;
					badgeEl.textContent = "已加载";
					badgeEl.className = "ts-badge ts-badge-ok";
					return;
				}
				var finished = response.indexOf("XU6J03M6") !== -1;
				var text = (finished ? response.replace(/XU6J03M6/g, "") : response) || "暂无日志信息。";
				if (area.value !== text) {
					var previousTop = area.scrollTop;
					var atBottom = area.scrollHeight - area.clientHeight - previousTop <= 4;
					area.value = text;
					area.scrollTop = atBottom ? area.scrollHeight : previousTop;
				}
				if (!finished) {
					logTimer = setTimeout(readLog, 500);
				} else {
					badgeEl.textContent = "已完成";
					badgeEl.className = "ts-badge ts-badge-ok";
					if (flag !== 1) {
						refreshAfterLog = true;
						countDownLog(6);
					}
				}
			},
			error: function(xhr, status) {
				if (status === "abort") return;
				area.value = xhr.status === 404 ? "暂无日志信息。" : "读取日志失败，请关闭后重试。";
				badgeEl.textContent = xhr.status === 404 ? "暂无日志" : "读取失败";
				badgeEl.className = "ts-badge " + (xhr.status === 404 ? "ts-badge-neutral" : "ts-badge-err");
			}
		});
	}
	readLog();
}

function closeCmdModal() {
	E("ts_cmd_modal").classList.add("ts-hidden");
}

function runCmdModal(type) {
	currentCmdType = type;
	var isStatus = type === "status";
	currentCmdFilename = isStatus ? "tailscale_status.txt" : "tailscale_netcheck.txt";

	E("ts_cmd_modal_title").textContent = isStatus ? "tailscale status 状态" : "tailscale netcheck 网络检测";
	E("ts_cmd_modal_note").textContent = isStatus
		? "展示当前路由器与 Tailnet 内各节点的连接状态、直连/中继方式及收发流量"
		: "检测当前网络的 UDP 连通性、NAT 类型、IPv4/IPv6 出口及各 DERP 中继延迟";
	var badgeEl = E("ts_cmd_status_badge");
	badgeEl.textContent = "检测中…";
	badgeEl.className = "ts-badge ts-badge-warn";

	var area = E("ts_cmd_area");
	area.value = isStatus ? "正在执行 tailscale status，请稍候…" : "正在执行 tailscale netcheck（约需数秒），请稍候…";

	E("ts_cmd_modal").classList.remove("ts-hidden");
	centerModalToMain("ts_cmd_modal");

	var id = parseInt(Math.random() * 100000000, 10);
	var postData = {
		"id": id,
		"method": isStatus ? "tailscale_status.sh" : "tailscale_ncheck.sh",
		"params": [],
		"fields": ""
	};
	$.ajax({
		type: "POST",
		cache: false,
		url: "/_api/",
		data: JSON.stringify(postData),
		dataType: "json",
		timeout: 25000,
		success: function(response) {
			if (response && response.result == id) {
				$.ajax({
					url: isStatus ? "/_temp/tailscale_status.txt" : "/_temp/tailscale_netcheck.txt",
					type: "GET",
					cache: false,
					dataType: "text",
					success: function(res) {
						area.value = res || "命令未返回内容。";
						badgeEl.textContent = "已完成";
						badgeEl.className = "ts-badge ts-badge-ok";
					},
					error: function() {
						area.value = "读取命令结果失败，请重试。";
						badgeEl.textContent = "读取失败";
						badgeEl.className = "ts-badge ts-badge-err";
					}
				});
			} else {
				area.value = "执行命令失败，请确认 Tailscale 正在运行。";
				badgeEl.textContent = "执行失败";
				badgeEl.className = "ts-badge ts-badge-err";
			}
		},
		error: function() {
			area.value = "请求超时或连接失败，请重试。";
			badgeEl.textContent = "请求超时";
			badgeEl.className = "ts-badge ts-badge-err";
		}
	});
}

function tailscale_status() {
	runCmdModal("status");
}

function tailscale_netcheck() {
	runCmdModal("netcheck");
}

function rerunCurrentCmd() {
	if (currentCmdType) runCmdModal(currentCmdType);
}

var HELP_DOCS = {
	network: {
		title: "使用网络（IPv4 / IPv6）",
		html: '<p>插件运行时，勾选或取消会立即放行或拦截对应协议的 Tailscale UDP 入站端口及 <code>tailscale0</code> 到本机的流量。插件关闭时，选择会在本页启动插件时应用。</p>'
			+ '<ol>'
			+ '<li>通常情况下，Tailscale 会自动使用所有可用网络（包括 IPv4 与 IPv6）作为 Endpoints 备选，并在客户端（Peer）通讯时自动选取直连通道（优先公网 IPv6 或 IPv4 打洞直连）。</li>'
			+ '<li>同时开启 IPv4 和 IPv6 时，Tailscale 会自动选择较快的协议；若希望强制走某一协议，可关闭另一项。</li>'
			+ '<li><strong>强制使用 IPv6：</strong>关闭 IPv4 开关，插件会用 iptables 丢弃 Tailscale 相关 IPv4 数据包，适合 IPv4 受限而 IPv6 速度良好的网络。</li>'
			+ '<li><strong>强制使用 IPv4：</strong>关闭 IPv6 开关即可避免走较慢的 IPv6 链路。</li>'
			+ '<li>可随时点击顶部「节点状态」查看当前与其他节点通讯所使用的 IP 协议。</li>'
			+ '</ol>'
	},
	routes: {
		title: "宣告路由表与接受路由表",
		html: '<p>插件运行时，勾选或取消会立即应用；插件关闭时，在本页启动插件后生效。</p>'
			+ '<p><strong>宣告路由表（--advertise-routes）：</strong>将本路由器 LAN 网段（如 <code>192.168.50.0/24</code>）或自定义子网/单机 IP 宣告给 Tailnet。其他开启了「接受路由表」的客户端即可直接访问这些内网设备。</p>'
			+ '<p><strong>接受路由表（--accept-routes）：</strong>接收同一 Tailnet 下其他节点宣告并已获批的子网路由。与本机 WAN 直连网段重叠的目的地址会优先经 WAN 访问，其余子网走 Tailscale。</p>'
			+ '<h4>典型场景</h4>'
			+ '<ul>'
			+ '<li><strong>单向访问内网：</strong>A 地路由器开启宣告路由表（<code>192.168.50.0/24</code>），B 地电脑或手机开启接受路由表，即可直接访问 A 地路由器、PC 与 NAS。</li>'
			+ '<li><strong>异地双路由互访：</strong>A/B 两地路由器使用不同 LAN 网段，双方均开启「宣告路由表」和「接受路由表」，两地局域网设备即可无缝互访。</li>'
			+ '</ul>'
			+ '<div class="ts-help-callout"><strong>注意事项：</strong><br/>1. 开启宣告后，还需在 Tailscale Admin 控制台的 <code>Edit route settings</code> 中批准该子网路由才会生效。<br/>2. 多个宣告节点请确保子网不冲突；如遇冲突可在控制台关闭冲突路由。<br/>3. 若开启插件后出现无法上网的情况，请先尝试关闭「接受路由表」。</div>'
	},
	exit: {
		title: "互联网出口（--advertise-exit-node）",
		html: '<p>开启后，本路由器将作为 Tailnet 的互联网出口节点（Exit Node），其他设备可将全部公网流量经由本路由器转发，实现类似 VPN 回家的效果。插件运行时切换立即生效。</p>'
			+ '<h4>启用步骤</h4>'
			+ '<ol>'
			+ '<li>打开本开关后，前往 Tailscale Admin 控制台，在对应设备的 <code>Edit route settings</code> 中勾选批准 <code>Use as exit node</code>。</li>'
			+ '<li>在手机或电脑端 Tailscale 客户端中选择本路由器作为 Exit Node（例如 iOS 客户端点击右上角 <code>...</code> → <code>Use Exit Node</code>）。</li>'
			+ '</ol>'
	},
	snat: {
		title: "SNAT 源地址转换",
		html: '<p>SNAT 决定远端设备经本路由器访问局域网时，目标设备看到哪个来源 IP。</p>'
			+ '<ul>'
			+ '<li><strong>开启：</strong>来源地址会改写为本路由器的 LAN IP（例如 <code>192.168.1.1</code>），局域网内 NAS 等设备会直接向路由器回包，兼容性最好。</li>'
			+ '<li><strong>关闭：</strong>保留请求到达路由器时的真实来源 IP，方便按来源记录日志或做 ACL 控制；需确保目标设备回包能经本路由器返回。若目标设备本身也运行 Tailscale，可能会拦截从 LAN 口进入且源地址为 Tailscale IP 的流量。</li>'
			+ '<li><strong>与互联网出口联动：</strong>存在系统 IPv4 WAN NAT 时，宣告出口节点后仍可手动切换 SNAT；若无系统 WAN NAT（常见于 AP、中继或 AiMesh 子节点），插件会自动强制开启 SNAT。</li>'
			+ '</ul>'
			+ '<p>首次安装默认关闭，升级保留已有设置。插件运行时切换对新连接立即生效。</p>'
	},
	compat: {
		title: "透明代理兼容模式",
		html: '<p>默认开启，适合手机或其他设备经本路由器上网，并同时使用路由器上的透明代理插件。</p>'
			+ '<p><strong>开启：</strong>将内核参数 <code>net.ipv4.conf.all.src_valid_mark</code> 设为 <code>0</code>，内核反查来源时忽略数据包标记。</p>'
			+ '<p><strong>关闭：</strong>设为 <code>1</code>，恢复 Tailscale 的默认路由策略行为。</p>'
			+ '<div class="ts-help-callout">如果通过命令行让本路由器使用另一台 Tailscale 设备作为 Exit Node，请关闭此模式，以免 WAN 回包被内核丢弃。插件运行时切换立即生效。</div>'
	},
	monitor: {
		title: "连接观测",
		html: '<p>选择一台设备后，路由器每 2 秒读取一次两端之间的全部流量。当前路径可能是直连、Peer Relay 对等中继或 DERP 中继。空闲时不推测路径。</p>'
			+ '<p><strong>只看流量</strong>不发送探测包。曲线显示最近 60 秒的速率，采样中断时留空。切换标签或关闭页面后继续采样。切换设备或重启观测会重新累计，切换测量方式保留累计值。</p>'
			+ '<p><strong>往返探测</strong>约每 4 秒发送一次 TSMP 探测，超时为 2.5 秒。P95 表示 95% 的成功样本延迟不超过该值。往返超时无法判断哪个方向丢包。</p>'
			+ '<p><strong>往返及双向探测</strong>需要两端互选并开启此模式，且允许两端在 Tailnet 内通过 UDP 44983 互访。每个方向约 2 秒发送一包，每 10 包为一组，最多统计最近 60 包。首次统计需约半分钟，缺少回报时显示等待。探测丢包率仅代表探测包。</p>'
			+ '<p>主动探测会带来少量流量，可能使连接保持活跃。要停止观测，在设备列表选择「关闭观测」。</p>'
	},
	memory: {
		title: "内存优化模式",
		html: '<p>建议选择 <strong>自动（推荐）</strong>：系统可识别内存 ≤ 300 MiB 采用极低内存模式，300～600 MiB 采用低内存模式，600～1200 MiB 采用均衡模式，更大内存设备使用 Go 默认值。</p>'
			+ '<p>各档位数值为 Go 运行时（<code>GOMEMLIMIT</code>）的软目标，不硬性限制进程实际常驻内存。过低的目标会增加垃圾回收频率与 CPU 开销，若影响转发吞吐可改用「标准模式」。</p>'
			+ '<p>统计中的「核心常驻」为当前 <code>tailscaled</code> 的 RSS 内存，「核心峰值」从最近一次启动开始计算。切换内存模式需要点击「重启插件」生效，期间连接会短暂中断。</p>'
	}
};

function openHelp(topic) {
	var titleEl = E("ts_help_title");
	var bodyEl = E("ts_help_content");
	var box = E("ts_help_modal").querySelector(".ts-modal");

	if (topic === "relay") {
		titleEl.textContent = "Peer Relay 配置与验证指南";
		bodyEl.innerHTML = E("peer_relay_help").innerHTML;
		if (box) box.classList.add("ts-modal-wide");
	} else {
		var doc = HELP_DOCS[topic];
		if (!doc) return;
		titleEl.textContent = doc.title;
		bodyEl.innerHTML = doc.html;
		if (box) box.classList.remove("ts-modal-wide");
	}
	E("ts_help_modal").classList.remove("ts-hidden");
	E("ts_help_scroll").scrollTop = 0;
	centerModalToMain("ts_help_modal");
}

function closeHelpModal() {
	E("ts_help_modal").classList.add("ts-hidden");
}

function copyTextarea(id) {
	try {
		var ta = E(id);
		if (!ta) return;
		if (window.isSecureContext && navigator.clipboard && navigator.clipboard.writeText) {
			navigator.clipboard.writeText(ta.value).then(function() {
				showToast("已复制到剪贴板");
			}, function() {
				ta.focus();
				ta.select();
				document.execCommand("copy");
				showToast("已复制到剪贴板");
			});
		} else {
			ta.focus();
			ta.select();
			document.execCommand("copy");
			showToast("已复制到剪贴板");
		}
	} catch (e) {}
}

function downloadTextarea(id, filename) {
	try {
		var ta = E(id);
		if (!ta) return;
		var blob = new Blob([ta.value || ""], { type: "text/plain;charset=utf-8" });
		var url = URL.createObjectURL(blob);
		var a = document.createElement("a");
		a.href = url;
		a.download = filename || "tailscale.txt";
		document.body.appendChild(a);
		a.click();
		document.body.removeChild(a);
		setTimeout(function() { try { URL.revokeObjectURL(url); } catch (e) {} }, 1000);
	} catch (e) {}
}
</script>
</head>
<body id="app" skin='<% nvram_get("sc_skin"); %>' onload="init();">
<div id="TopBanner"></div>
<div id="Loading" class="popup_bg"></div>

<table class="content" align="center" cellpadding="0" cellspacing="0">
	<tr>
		<td width="17">&nbsp;</td>
		<td valign="top" width="202">
			<div id="mainMenu"></div>
			<div id="subMenu"></div>
		</td>
		<td valign="top">
			<div id="tabMenu" class="submenuBlock"></div>
			<table width="98%" border="0" align="left" cellpadding="0" cellspacing="0">
				<tr>
					<td align="left" valign="top">
						<table width="760px" border="0" cellpadding="0" cellspacing="0" bordercolor="#6b8fa3" class="FormTitle" id="FormTitle">
							<tr>
								<td bgcolor="#4D595D" colspan="3" valign="top">
									<div class="ts-wrap">
										<!-- Header -->
										<div class="ts-header">
											<div class="ts-title-group">
												<span class="ts-title">Tailscale 零配置组网</span>
												<div class="ts-meta-row">
													<span id="ts_plugin_ver_badge" class="ts-badge">插件 v—</span>
													<span id="ts_core_ver_badge" class="ts-badge ts-badge-neutral">核心 检测中</span>
													<a class="ts-badge ts-badge-link" href="https://github.com/koolshare/rogsoft/blob/master/tailscale/Changelog.txt" target="_blank" rel="noopener noreferrer">更新日志 ↗</a>
												</div>
											</div>
											<div class="ts-header-actions">
												<button type="button" class="ts-btn ts-btn-back" onclick="reload_Soft_Center();">
													<svg class="ts-back-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
														<polyline points="9 14 4 9 9 4"></polyline>
														<path d="M20 20v-7a4 4 0 0 0-4-4H4"></path>
													</svg>
													<span>返回软件中心</span>
												</button>
											</div>
										</div>

										<!-- Hero Status & Master Switch Card -->
										<div id="ts_hero" class="ts-card ts-card-hero">
											<svg class="ts-mesh" viewBox="0 0 250 96" fill="none" aria-hidden="true" focusable="false">
												<defs>
													<linearGradient id="ts_mesh_fade">
														<stop stop-color="currentColor" stop-opacity="0"/>
														<stop offset=".5" stop-color="currentColor" stop-opacity=".7"/>
														<stop offset="1" stop-color="currentColor" stop-opacity="0"/>
													</linearGradient>
												</defs>
												<path stroke="url(#ts_mesh_fade)" opacity=".65" d="M0 53 52 19 113 49 163 23 238 46M0 26 52 19 89-8M34 83 113 49 181 74 244 40M113 49 136-5M163 23 198-3M163 23 181 74M52 19 34 83M181 74 242 88"/>
												<g fill="currentColor">
													<circle cx="52" cy="19" r="2.5" opacity=".7"/>
													<circle cx="113" cy="49" r="3"/>
													<circle class="ts-mesh-glow" cx="113" cy="49" r="9"/>
													<circle cx="163" cy="23" r="2.3"/>
													<circle cx="181" cy="74" r="2.5" opacity=".7"/>
													<circle cx="34" cy="83" r="1.7" opacity=".5"/>
													<g class="ts-mesh-signal">
														<circle r="5" opacity=".24"/><circle r="2.1" fill="var(--ts-ip-color)"/>
													</g>
													<g class="ts-mesh-signal ts-mesh-return">
														<circle r="4" opacity=".24"/><circle r="1.8" fill="var(--ts-ip-color)"/>
													</g>
												</g>
											</svg>
											<div class="ts-status-top">
												<div class="ts-status-main" role="status" aria-live="polite">
													<button type="button" id="ts_ip_btn" class="ts-ip ts-hidden" onclick="copyTailnetIP();" title="点击复制 Tailscale 地址"></button>
													<span id="ts_status_pill" class="ts-status-pill">
														<span id="ts_status_dot" class="ts-dot"></span>
														<span id="ts_status_pill_text">检测中</span>
													</span>
													<span id="tailscale_status" class="ts-status-line">正在获取运行状态…</span>
													<span id="ts_auth_action" class="ts-hidden"></span>
												</div>
												<span id="tailscale_enable_guard" class="ts-guard">
													<label class="ts-master-switch" for="tailscale_enable">
														<span class="ts-master-switch-label">启用 Tailscale</span>
														<span class="ts-switch">
															<input id="tailscale_enable" type="checkbox" aria-label="启用 Tailscale" />
															<span class="ts-slider"></span>
														</span>
													</label>
													<button type="button" class="ts-lock-help" aria-label="Tailscale 启停开关暂不可用，查看原因" aria-describedby="ts_lock_tip"></button>
												</span>
											</div>

											<div id="ts_traffic" class="ts-traffic ts-hidden">
												<span><svg class="ts-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" focusable="false" aria-hidden="true"><path d="M12 4v15m-6-6 6 6 6-6"/></svg>累计接收 <b id="ts_rx"></b></span>
												<span><svg class="ts-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" focusable="false" aria-hidden="true"><path d="M12 20V5m-6 6 6-6 6 6"/></svg>累计发送 <b id="ts_tx"></b></span>
												<span id="ts_iface_meta" class="ts-iface-meta"></span>
											</div>

											<div class="ts-status-bottom">
												<div class="ts-quick-actions">
													<button type="button" id="tailscale_status_btn" class="ts-btn ts-btn-sm ts-btn-tool" onclick="tailscale_status();" disabled="disabled" title="tailscale status"><svg class="ts-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" focusable="false" aria-hidden="true"><path d="M10.8 6.8 6.5 15M13.3 6.8l4.1 8.2M8.1 18h7.8"/><circle cx="12" cy="4.5" r="3"/><circle cx="5" cy="18" r="3"/><circle cx="19" cy="18" r="3"/></svg>节点状态</button>
													<button type="button" id="tailscale_netcheck_btn" class="ts-btn ts-btn-sm ts-btn-tool" onclick="tailscale_netcheck();" title="tailscale netcheck"><svg class="ts-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" focusable="false" aria-hidden="true"><path d="M2 13h5l3.1-9 4 16 3.2-10 1.6 3H22"/></svg>网络检测</button>
													<a id="tailscale_website" class="ts-btn ts-btn-sm ts-btn-quiet" href="https://login.tailscale.com/admin" target="_blank" rel="noopener noreferrer">管理控制台 ↗</a>
												</div>
												<div class="ts-quick-actions">
													<button type="button" class="ts-btn ts-btn-sm ts-btn-quiet" onclick="get_log(1);"><svg class="ts-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" focusable="false" aria-hidden="true"><path d="M14 3H6a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V9zM14 3v6h6M8 13h8m-8 4h5"/></svg>插件日志</button>
													<button type="button" class="ts-btn ts-btn-sm ts-btn-quiet" onclick="get_log(2);"><svg class="ts-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" focusable="false" aria-hidden="true"><rect x="2" y="4" width="20" height="16" rx="3"/><path d="m6 9 3 3-3 3m6 0h5"/></svg>核心日志</button>
													<span id="tailscale_jion_btn_guard" class="ts-guard ts-hidden">
														<button type="button" id="tailscale_jion_btn" class="ts-btn ts-btn-sm ts-hidden" onclick="save();"><svg class="ts-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.9" stroke-linecap="round" stroke-linejoin="round" focusable="false" aria-hidden="true"><path d="M4.5 9A8 8 0 1 1 4 15M4 3v6h6"/></svg>重启插件</button>
														<button type="button" class="ts-lock-help" aria-label="重启插件暂不可用，查看原因" aria-describedby="ts_lock_tip"></button>
													</span>
												</div>
											</div>
										</div>

										<!-- Settings tabs: aria-controls selects a panel, data-note selects its optional header note. -->
										<div class="ts-card">
											<div class="ts-tab-head">
												<div id="ts_settings_tabs" class="ts-tabs" role="tablist" aria-label="Tailscale 功能">
													<button type="button" class="ts-tab" id="ts_network_tab" role="tab" aria-controls="tailscale_main" data-note="ts_live_note" aria-selected="true">
														<svg class="ts-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" focusable="false" aria-hidden="true">
															<path d="M3 6h3m5 0h10M3 18h10m5 0h3M3 12h8m5 0h5"/>
															<circle cx="8.5" cy="6" r="2.5"/><circle cx="13.5" cy="12" r="2.5"/><circle cx="15.5" cy="18" r="2.5"/>
														</svg>
														网络配置
													</button>
													<button type="button" class="ts-tab" id="ts_memory_tab" role="tab" aria-controls="ts_memory" data-note="ts_memory_note" aria-selected="false" tabindex="-1">
														<svg class="ts-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" focusable="false" aria-hidden="true">
															<rect x="2" y="5" width="20" height="13" rx="2"/>
															<path d="M6 9v5m4-5v5m4-5v5m4-5v5M6 18v2m4-2v2m4-2v2m4-2v2"/>
														</svg>
														内存统计
													</button>
													<button type="button" class="ts-tab" id="ts_monitor_tab" role="tab" aria-controls="tailscale_monitor" data-note="ts_monitor_note" aria-selected="false" tabindex="-1">
														<svg class="ts-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" focusable="false" aria-hidden="true">
															<path d="M2 12h5l3-8 4 16 3-8h5"/>
														</svg>
														连接观测
													</button>
												</div>
												<span id="ts_live_note" class="ts-card-sub" role="status">正在读取配置…</span>
												<span id="ts_monitor_note" class="ts-card-sub ts-hidden">
													<span id="tsmon-state">正在读取…</span>
													<button type="button" class="ts-help-btn" onclick="openHelp('monitor');" aria-label="查看连接观测说明" title="查看连接观测说明">?</button>
												</span>
												<span id="ts_memory_note" class="ts-card-sub ts-hidden">
													<span id="ts-mem-current">等待读取内存数据…</span>
													<button type="button" id="ts_mem_help" class="ts-help-btn" onclick="openHelp('memory');" aria-label="查看内存优化说明" title="查看内存优化说明">?</button>
												</span>
											</div>

											<div id="tailscale_main" class="ts-setting-list" role="tabpanel" aria-labelledby="ts_network_tab">
												<!-- Use Network -->
												<div class="ts-setting-row">
													<div class="ts-setting-info">
														<div class="ts-setting-title-line">
															<span class="ts-setting-title">使用网络协议</span>
															<button type="button" class="ts-help-btn" onclick="openHelp('network');" title="查看说明">?</button>
														</div>
													</div>
													<div class="ts-setting-ctrl">
														<div class="ts-proto-group">
															<label class="ts-toggle-chip" for="tailscale_ipv4_enable">
																<span>IPv4</span>
																<span class="ts-switch ts-switch-sm">
																	<input type="checkbox" id="tailscale_ipv4_enable" checked="checked" />
																	<span class="ts-slider"></span>
																</span>
															</label>
															<label class="ts-toggle-chip" for="tailscale_ipv6_enable">
																<span>IPv6</span>
																<span class="ts-switch ts-switch-sm">
																	<input type="checkbox" id="tailscale_ipv6_enable" checked="checked" />
																	<span class="ts-slider"></span>
																</span>
															</label>
														</div>
													</div>
												</div>

												<!-- Advertise Routes -->
												<div class="ts-setting-row ts-setting-route">
													<div class="ts-setting-info">
														<div class="ts-setting-title-line">
															<span class="ts-setting-title" id="ts_lan_title">宣告 LAN 网段</span>
															<button type="button" class="ts-help-btn" onclick="openHelp('routes');" aria-label="宣告 LAN 网段说明" title="查看说明">?</button>
														</div>
													</div>
													<div class="ts-setting-ctrl ts-route-box" data-route-tip="ts-route-lan-tip">
														<code id="tailscale_lan_label">待获取</code>
														<label class="ts-switch ts-switch-sm" for="tailscale_advertise_routes">
															<input type="checkbox" id="tailscale_advertise_routes" aria-labelledby="ts_lan_title tailscale_lan_label" aria-describedby="ts-route-lan-tip" checked="checked" />
															<span class="ts-slider"></span>
														</label>
													</div>
												</div>

												<div class="ts-setting-row ts-setting-route">
													<div class="ts-setting-info">
														<div class="ts-setting-title-line">
															<span class="ts-setting-title">宣告自定义网段</span>
															<button type="button" class="ts-help-btn" onclick="openHelp('routes');" aria-label="宣告自定义网段说明" title="查看说明">?</button>
														</div>
													</div>
													<div class="ts-setting-ctrl ts-route-box" data-route-tip="ts-route-custom-tip">
														<button type="button" id="ts_custom_edit_btn" class="ts-route-edit" aria-expanded="false" aria-controls="ts_custom_editor" disabled="disabled">
															<span id="ts_route_empty">读取中…</span>
															<code id="ts_route_first" class="ts-hidden"></code>
															<span id="ts_route_count" class="ts-route-count ts-hidden"></span>
															<svg id="ts_route_pencil" class="ts-hidden" width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
																<path d="M15 5l4 4M4 20l4-1L21 6l-4-4L4 15z"></path>
															</svg>
														</button>
														<span id="tailscale_custom_routes_guard" class="ts-guard">
															<label class="ts-switch ts-switch-sm" for="tailscale_custom_routes" title="开启或关闭自定义网段宣告">
																<input type="checkbox" id="tailscale_custom_routes" aria-describedby="ts-route-custom-tip" aria-label="宣告自定义网段" />
																<span class="ts-slider"></span>
															</label>
															<button type="button" class="ts-lock-help" aria-label="自定义网段开关暂不可用，查看原因" aria-describedby="ts_lock_tip"></button>
														</span>
													</div>
												</div>
												<div id="ts_custom_editor" class="ts-route-editor ts-hidden">
													<label class="ts-route-box-label" for="tailscale_custom_prefixes">编辑全部网段</label>
													<textarea id="tailscale_custom_prefixes" class="ts-input" rows="1" aria-describedby="ts_custom_note" spellcheck="false" autocomplete="off" placeholder="192.168.1.1/32; 10.0.0.0/24"></textarea>
													<div class="ts-route-editor-foot">
														<span id="ts_custom_note" class="ts-card-sub">多个网段用英文分号分隔，单个 IP 自动补掩码。</span>
														<button type="button" id="ts_custom_cancel_btn" class="ts-btn ts-btn-sm">取消</button>
														<button type="button" id="ts_custom_apply_btn" class="ts-btn ts-btn-primary ts-btn-sm">完成</button>
													</div>
												</div>
												<div id="ts_custom_pending" role="status" class="ts-route-pending ts-hidden"></div>

												<!-- Accept Routes -->
												<div class="ts-setting-row">
													<div class="ts-setting-info">
														<div class="ts-setting-title-line">
															<span class="ts-setting-title">接受路由表</span>
															<button type="button" class="ts-help-btn" onclick="openHelp('routes');" title="查看说明">?</button>
														</div>
													</div>
													<div class="ts-setting-ctrl">
														<label class="ts-switch ts-switch-sm" for="tailscale_accept_routes">
															<input type="checkbox" id="tailscale_accept_routes" aria-label="接受路由表" checked="checked" />
															<span class="ts-slider"></span>
														</label>
													</div>
												</div>

												<!-- Exit Node -->
												<div class="ts-setting-row">
													<div class="ts-setting-info">
														<div class="ts-setting-title-line">
															<span class="ts-setting-title">互联网出口</span>
															<button type="button" class="ts-help-btn" onclick="openHelp('exit');" title="查看说明">?</button>
														</div>
													</div>
													<div class="ts-setting-ctrl">
														<label class="ts-switch ts-switch-sm" for="tailscale_exit_node">
															<input type="checkbox" id="tailscale_exit_node" aria-label="互联网出口" />
															<span class="ts-slider"></span>
														</label>
													</div>
												</div>

												<!-- Peer Relay -->
												<div class="ts-setting-row">
													<div class="ts-setting-info">
														<div class="ts-setting-title-line">
															<span class="ts-setting-title">Peer Relay 自建中继</span>
															<button type="button" id="relay_hint" class="ts-help-btn" onclick="openHelp('relay');" title="查看配置与验证指南">?</button>
														</div>
													</div>
													<div class="ts-setting-ctrl">
														<label class="ts-switch ts-switch-sm" for="tailscale_peer_relay">
															<input type="checkbox" id="tailscale_peer_relay" aria-label="Peer Relay 自建中继" />
															<span class="ts-slider"></span>
														</label>
													</div>
												</div>

												<!-- SNAT -->
												<div class="ts-setting-row">
													<div class="ts-setting-info">
														<div class="ts-setting-title-line">
															<span class="ts-setting-title" id="snat_hint">SNAT 源地址转换</span>
															<span id="ts_snat_forced_badge" class="ts-badge ts-badge-warn ts-hidden">出口节点强制开启</span>
															<button type="button" class="ts-help-btn" onclick="openHelp('snat');" title="查看说明">?</button>
														</div>
													</div>
													<div class="ts-setting-ctrl">
														<label class="ts-switch ts-switch-sm" for="tailscale_snat">
															<input type="checkbox" id="tailscale_snat" aria-labelledby="snat_hint" disabled="disabled" />
															<span class="ts-slider"></span>
														</label>
													</div>
												</div>

												<!-- Transparent Proxy Compat -->
												<div class="ts-setting-row">
													<div class="ts-setting-info">
														<div class="ts-setting-title-line">
															<span class="ts-setting-title" id="proxy_compat_hint">透明代理兼容模式</span>
															<button type="button" class="ts-help-btn" onclick="openHelp('compat');" title="查看说明">?</button>
														</div>
														<span id="ts_mark_description" class="ts-hidden">当前内核值 src_valid_mark=<span id="tailscale_mark_actual">…</span></span>
													</div>
													<div class="ts-setting-ctrl">
														<label class="ts-switch ts-switch-sm" for="tailscale_proxy_compat">
															<input type="checkbox" id="tailscale_proxy_compat" aria-labelledby="proxy_compat_hint" aria-describedby="ts_mark_description" checked="checked" />
															<span class="ts-slider"></span>
														</label>
													</div>
												</div>
											</div>

											<div id="ts_memory" class="ts-hidden" role="tabpanel" aria-labelledby="ts_memory_tab">
												<div id="ts_mem_details">
													<div class="ts-mem-bar">
														<div class="ts-mem-controls">
															<select id="tailscale_mem_mode" disabled="disabled" class="ts-select ts-mem-select" aria-label="内存优化模式" aria-describedby="ts-mem-note">
																<option value="auto">自动（推荐）</option>
																<option value="standard">标准模式</option>
																<option value="low">低内存模式</option>
																<option value="tiny">极低内存模式</option>
															</select>
															<span id="ts-mem-note" class="ts-mem-note">等待读取</span>
														</div>
														<span id="ts_mem_apply_btn_guard" class="ts-guard ts-hidden">
															<button type="button" id="ts_mem_apply_btn" class="ts-btn ts-btn-primary ts-btn-sm ts-hidden" onclick="save();">重启以应用</button>
															<button type="button" class="ts-lock-help" aria-label="重启以应用内存设置暂不可用，查看原因" aria-describedby="ts_lock_tip"></button>
														</span>
													</div>

													<div id="ts_mem_grid" class="ts-kpi-grid">
														<div class="ts-kpi-item">
															<span class="ts-kpi-label">系统总量</span>
															<span id="ts-mem-total" class="ts-kpi-value">—</span>
														</div>
														<div class="ts-kpi-item">
															<span class="ts-kpi-label">系统可用</span>
															<span id="ts-mem-free" class="ts-kpi-value">—</span>
														</div>
														<div class="ts-kpi-item">
															<span class="ts-kpi-label">核心常驻</span>
															<span id="ts-mem-rss" class="ts-kpi-value">—</span>
														</div>
														<div class="ts-kpi-item">
															<span class="ts-kpi-label">核心峰值</span>
															<span id="ts-mem-peak" class="ts-kpi-value">—</span>
														</div>
													</div>
												</div>
											</div>
											<div id="tailscale_monitor" class="ts-hidden" role="tabpanel" aria-labelledby="ts_monitor_tab">
												<div class="mon-controls">
													<label for="tsmon-peer">观测设备
														<select id="tsmon-peer" class="ts-select" disabled>
															<option value="">关闭观测</option>
														</select>
													</label>
													<label for="tsmon-mode">测量方式
														<select id="tsmon-mode" class="ts-select" disabled>
															<option value="passive">只看流量</option>
															<option value="round">往返探测</option>
															<option value="dual">往返及双向探测</option>
														</select>
													</label>
												</div>
												<div id="tsmon-note" role="status" hidden></div>
												<div id="tsmon-empty">
													<svg width="72" height="36" viewBox="0 0 72 36" fill="none" stroke="currentColor" stroke-width="1.7" aria-hidden="true">
														<circle cx="7" cy="18" r="4"/><circle cx="65" cy="18" r="4"/>
														<path d="M11 18h13l5-11 8 22 6-16 4 5h14" stroke-linejoin="round"/>
													</svg>
													<strong id="tsmon-prompt">正在读取设备列表…</strong>
													<span id="tsmon-hint"></span>
												</div>
												<div id="tsmon-readings" hidden>
													<div class="mon-route">
														<span id="tsmon-self"></span>
														<span id="tsmon-path"></span>
														<span id="tsmon-remote"></span>
													</div>
													<div id="tsmon-endpoint"></div>
													<div class="mon-flows">
														<div class="mon-tx">
															<div><i></i>上传 <strong id="tsmon-txrate">—</strong></div>
															<span>累计上传 <b id="tsmon-txtotal">—</b></span>
														</div>
														<div class="mon-rx">
															<div><i></i>下载 <strong id="tsmon-rxrate">—</strong></div>
															<span>累计下载 <b id="tsmon-rxtotal">—</b></span>
														</div>
													</div>
													<figure class="mon-chart" aria-label="最近 60 秒上传与下载速率">
														<div class="mon-scale"><span id="tsmon-scale">—</span><span>0</span></div>
														<svg viewBox="0 0 600 90" preserveAspectRatio="none" role="img" aria-label="上传为实线，下载为虚线">
															<path class="mon-grid" d="M0 2H600 M0 30H600 M0 58H600 M0 86H600"></path>
															<path id="tsmon-txline" class="mon-tx"></path>
															<path id="tsmon-rxline" class="mon-rx"></path>
														</svg>
														<figcaption><span>60 秒前</span><span>30 秒前</span><span>现在</span></figcaption>
													</figure>
													<div id="tsmon-since"></div>
													<section id="tsmon-quality" hidden>
														<div class="mon-heading"><strong>往返探测</strong><span>最近最多 60 次 TSMP 探测</span></div>
														<div class="mon-metrics">
															<div>当前延迟<strong id="tsmon-rtt">—</strong></div>
															<div>P95 延迟<strong id="tsmon-p95">—</strong></div>
															<div>往返丢包<strong id="tsmon-round">—</strong><small id="tsmon-round-count"></small></div>
														</div>
													</section>
													<section id="tsmon-direction" hidden>
														<div class="mon-heading"><strong>分方向丢包</strong><span>按接收端回报统计</span></div>
														<div class="mon-metrics">
															<div><span id="tsmon-up-label"></span><strong id="tsmon-up">—</strong><small id="tsmon-up-count"></small></div>
															<div><span id="tsmon-down-label"></span><strong id="tsmon-down">—</strong><small id="tsmon-down-count"></small></div>
														</div>
														<div id="tsmon-pairnote"></div>
													</section>
												</div>
											</div>
										</div>

										<!-- Card: Virtual Interface Status -->
										<div id="tailscale_tcnets" class="ts-card ts-hidden">
											<div class="ts-card-head">
												<div class="ts-card-title">
													<span>网口状态</span>
													<span id="ts_iface_count" class="ts-badge ts-badge-neutral">0 个接口</span>
												</div>
												<span class="ts-card-sub">实时采集 Tailscale 虚拟网口与收发统计</span>
											</div>
											<div class="ts-table-wrap">
												<table id="tailscale_tcnets_status" class="ts-table">
													<thead>
														<tr>
															<th style="width:22%">接口</th>
															<th style="width:34%">IP 地址</th>
															<th style="width:22%">下行流量</th>
															<th style="width:22%">上行流量</th>
														</tr>
													</thead>
													<tbody id="tailscale_tcnets_tbody"></tbody>
												</table>
											</div>
										</div>

										<!-- Sponsor Notice -->
										<div class="ts-notice">
											<div class="ts-notice-body">
												<span class="ts-notice-tag">推荐</span>
												<span>搭建国内 DERP 服务器，支持 Peer Relay 与 API 一键配置</span>
												<a class="ts-notice-cta" href="https://www.vx.link/?tmpui_page=/signup.html&rel=IP4OV65KIA" target="_blank" rel="noopener noreferrer">vx.link ↗</a>
											</div>
										</div>
									</div>
								</td>
							</tr>
						</table>
					</td>
				</tr>
			</table>
		</td>
		<td width="10" align="center" valign="top"></td>
	</tr>
</table>
<div id="footer"></div>

<!-- Log Modal (Submit / Plugin Log / Core Log) -->
<div id="ts_log_modal" class="ts-modal-mask ts-hidden">
	<div class="ts-modal">
		<div class="ts-modal-head">
			<div class="ts-modal-title">
				<span id="loading_block_title">Tailscale 日志信息</span>
				<span id="ts_log_status_badge" class="ts-badge ts-badge-neutral">查看中</span>
			</div>
			<button type="button" class="ts-modal-close" onclick="hideWBLoadingBar();" title="关闭">&times;</button>
		</div>
		<div class="ts-modal-body">
			<div id="ts_log_modal_note" class="ts-modal-note"></div>
			<textarea id="log_content" class="ts-modal-textarea" readonly="readonly" autocomplete="off" autocorrect="off" autocapitalize="off" spellcheck="false"></textarea>
		</div>
		<div class="ts-modal-foot">
			<button type="button" id="ts_log_refresh_btn" class="ts-btn ts-btn-sm" onclick="refreshCurrentLog();">刷新日志</button>
			<button type="button" class="ts-btn ts-btn-sm" onclick="copyTextarea('log_content');">复制日志</button>
			<button type="button" class="ts-btn ts-btn-sm" onclick="downloadTextarea('log_content', 'tailscale_log.txt');">下载日志</button>
			<button type="button" id="ok_button1" class="ts-btn ts-btn-primary ts-btn-sm" onclick="hideWBLoadingBar();">关闭</button>
		</div>
	</div>
</div>

<!-- Command Output Modal (tailscale status / tailscale netcheck) -->
<div id="ts_cmd_modal" class="ts-modal-mask ts-hidden">
	<div class="ts-modal ts-modal-wide">
		<div class="ts-modal-head">
			<div class="ts-modal-title">
				<span id="ts_cmd_modal_title">tailscale status</span>
				<span id="ts_cmd_status_badge" class="ts-badge ts-badge-warn">检测中…</span>
			</div>
			<button type="button" class="ts-modal-close" onclick="closeCmdModal();" title="关闭">&times;</button>
		</div>
		<div class="ts-modal-body">
			<div id="ts_cmd_modal_note" class="ts-modal-note"></div>
			<textarea id="ts_cmd_area" class="ts-modal-textarea is-nowrap" readonly="readonly" autocomplete="off" autocorrect="off" autocapitalize="off" spellcheck="false"></textarea>
		</div>
		<div class="ts-modal-foot">
			<button type="button" class="ts-btn ts-btn-sm" onclick="rerunCurrentCmd();">重新检测</button>
			<button type="button" class="ts-btn ts-btn-sm" onclick="copyTextarea('ts_cmd_area');">复制内容</button>
			<button type="button" class="ts-btn ts-btn-sm" onclick="downloadTextarea('ts_cmd_area', currentCmdFilename);">下载结果</button>
			<button type="button" class="ts-btn ts-btn-primary ts-btn-sm" onclick="closeCmdModal();">关闭</button>
		</div>
	</div>
</div>

<!-- Help & Guide Modal -->
<div id="ts_help_modal" class="ts-modal-mask ts-hidden">
	<div class="ts-modal">
		<div class="ts-modal-head">
			<div class="ts-modal-title">
				<span id="ts_help_title">使用说明</span>
			</div>
			<button type="button" class="ts-modal-close" onclick="closeHelpModal();" title="关闭">&times;</button>
		</div>
		<div class="ts-modal-body">
			<div id="ts_help_scroll" class="ts-help-scroll">
				<div id="ts_help_content" class="ts-help-content"></div>
			</div>
		</div>
		<div class="ts-modal-foot">
			<button type="button" class="ts-btn ts-btn-primary ts-btn-sm" onclick="closeHelpModal();">我知道了</button>
		</div>
	</div>
</div>

<!-- Hidden Peer Relay Guide Content Template -->
<div id="peer_relay_help" class="ts-hidden">
	<p>开启后，本路由器可为同一 Tailnet 内的两台设备转发加密流量。两端优先直连，无法直连时才会尝试中继。此项默认关闭，插件运行时切换立即生效。</p>
	<h4>1. 开启中继并检查端口</h4>
	<p>在充当中继的路由器上开启 Peer Relay。通信两端都要能到达它的 <code>UDP 40000</code> 端口。如果路由器在上级 NAT 后，请检查上级的防火墙和端口转发。</p>
	<h4>2. 在 Tailscale 后台添加授权</h4>
	<p>以管理员身份打开 <a href="https://console.tailscale.com/admin/acls/file" target="_blank" rel="noopener noreferrer">Access controls → JSON editor</a>，在现有策略中查找 <code>"grants"</code>。方括号 <code>[ ]</code> 表示数组，可以放多项；花括号 <code>{ }</code> 表示对象。最外层的对象是整份策略，<code>grants</code> 数组里的每个对象是一条授权规则。</p>
	<p><strong>还没有 grants：</strong>在整份策略最后一个 <code>}</code> 前，加入示例中从 <code>"grants": [</code> 到配对的 <code>]</code> 这一段。<br/>
	<strong>已经有 grants：</strong>找到它配对的 <code>]</code>，在这个括号前只追加示例中包含 <code>src</code>、<code>dst</code>、<code>app</code> 的那一个 <code>{ … }</code>。如果原来是 <code>"grants": []</code>，把这条规则放在空方括号中即可。</p>
	<p>已有内容和新增内容之间用一个英文逗号 <code>,</code> 隔开。保留已有规则和其他设置，换成自己 Machines 页面上的 Tailscale IP 后再保存：</p>
<pre>{
  // 保留原有的 "acls"、"ssh"、"derpMap" 等设置
  // 此处演示新增 "grants" 数组的位置
  "grants": [
    {
      "src": ["100.91.181.19", "100.110.207.101"],
      "dst": ["100.85.28.50", "100.114.147.36"],
      "app": {"tailscale.com/cap/relay": []}
    }
  ]
}</pre>
	<p><strong>src 填谁？</strong>填允许借用中继的设备（通信两端都列入 <code>src</code>）。<br/>
	<strong>dst 填谁？</strong>填已开启 Peer Relay、可提供中继的路由器；只有一台中继时，方括号里只留它的地址。</p>
	<p><code>"tailscale.com/cap/relay": []</code> 授予使用中继的权限，空数组表示无需填写参数。节点间的具体访问权限仍由原有 ACL 规则决定。</p>
	<h4>3. 确认流量实际走哪条路</h4>
	<p>在源设备上测试目标设备的 Tailscale IP，并在传输数据时查看 <code>tailscale status</code> 中的状态行：</p>
<pre>tailscale ping --c=5 --until-direct=false 100.110.207.101
tailscale status</pre>
	<p>看到 <code>peer-relay</code> 表示这段流量经过自建中继；<code>direct</code> 表示两端已直连，属于正常结果；<code>relay</code> 或 <code>via DERP(...)</code> 表示当前走官方 DERP，可在持续传输期间再查一次。</p>
	<p>要确认具体是哪台路由器在转发，可在中继路由器上运行 <code>tailscale debug peer-relay-sessions</code>，持续传输时再次运行，观察对应会话的收发计数是否增长。</p>
</div>

<!-- Floating Route Tips -->
<div id="ts-route-lan-tip" class="ts-route-tip" role="tooltip" hidden="hidden">勾选后宣告本机整个 LAN 网段，请在 Tailscale 管理控制台批准该子网路由。只想共享 LAN 里的一台 NAS 时，请关闭此项，在自定义网段中填写 NAS 的地址。</div>
<div id="ts-route-custom-tip" class="ts-route-tip" role="tooltip" hidden="hidden">
	<div id="ts_route_preview" class="ts-route-preview ts-hidden"></div>
	<span id="ts_route_guide">点击地址编辑网段。IPv4 限私有地址 /24～/32，IPv6 限本地 ULA（fd00::/8）/64～/128，排除 Tailscale 自用段。单个 IP 自动补 /32 或 /128。同时开启 LAN 网段时两者不能重叠。关闭宣告会保留已保存的列表，新路由需在 Tailscale 后台批准。</span>
</div>

<div id="ts_lock_tip" class="ts-route-tip" role="tooltip" hidden="hidden"></div>

<!-- Toast -->
<div id="ts_toast" class="ts-toast ts-hidden" role="status" aria-atomic="true">
	<span id="ts_toast_spin" class="ts-spinner ts-hidden"></span>
	<span id="ts_toast_text"></span>
</div>
</body>
</html>
