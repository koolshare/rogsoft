<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head>
<!-- plugin version: 3.2 | frpc: 0.72.1 -->
<meta http-equiv="X-UA-Compatible" content="IE=Edge"/>
<meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
<meta HTTP-EQUIV="Pragma" CONTENT="no-cache"/>
<meta HTTP-EQUIV="Expires" CONTENT="-1"/>
<link rel="shortcut icon" href="images/favicon.png"/>
<link rel="icon" href="images/favicon.png"/>
<title>软件中心 - Frpc 内网穿透</title>
<link rel="stylesheet" type="text/css" href="index_style.css" />
<link rel="stylesheet" type="text/css" href="form_style.css" />
<link rel="stylesheet" type="text/css" href="usp_style.css" />
<link rel="stylesheet" type="text/css" href="css/element.css" />
<link rel="stylesheet" type="text/css" href="res/softcenter.css" />
<script type="text/javascript" src="/js/jquery.js"></script>
<script type="text/javascript" src="/state.js"></script>
<script type="text/javascript" src="/popup.js"></script>
<script type="text/javascript" src="/help.js"></script>
<script type="text/javascript" src="/validator.js"></script>
<script type="text/javascript" src="/general.js"></script>
<script type="text/javascript" src="/res/softcenter.js"></script>
<style type="text/css">
/* ==================== Theme Variables (Aligned with SDN.asp & softcenter.css) ==================== */
/* Default: ASUSWRT (RT-BE88U / Merlin dark slate) */
#app {
	--frpc-radius: 8px;
	--frpc-radius-sm: 5px;
	--frpc-radius-pill: 999px;
	--frpc-panel-bg: transparent;
	--frpc-accent: #4cb5ff;
	--frpc-accent-strong: #1b6f8a;
	--frpc-accent-secondary: #4cb5ff;
	--frpc-accent-soft: rgba(37, 128, 232, 0.18);
	--frpc-accent-border: rgba(76, 181, 255, 0.45);
	--frpc-title-accent: #f0f4f8;
	--frpc-btn-bg: #1b6f8a;
	--frpc-btn-border: #2992b3;
	--frpc-btn-hover: #2383a1;
	--frpc-btn-text: #ffffff;
	--frpc-switch-on: #1f8ab0;
	--frpc-surface: rgba(0, 0, 0, 0.22);
	--frpc-surface-alt: rgba(0, 0, 0, 0.28);
	--frpc-border: rgba(255, 255, 255, 0.14);
	--frpc-text: #f0f4f8;
	--frpc-muted: #b8c7d4;
	--frpc-input-bg: rgba(15, 22, 26, 0.68);
	--frpc-input-border: rgba(255, 255, 255, 0.2);
	--frpc-input-text: #f8fafc;
	--frpc-code-bg: #14191d;
	--frpc-code-text: #d6e4ee;
	--frpc-ok: #22c55e;
	--frpc-ok-soft: rgba(34, 197, 94, 0.16);
	--frpc-warn: #f0ad4e;
	--frpc-warn-soft: rgba(240, 173, 78, 0.15);
	--frpc-err: #ef4444;
	--frpc-err-soft: rgba(239, 68, 68, 0.16);
	--frpc-shadow: 0 2px 10px rgba(0, 0, 0, 0.18);
	--frpc-modal-bg: #263238;
}

/* ROG Theme (Aligned with sdn_ROG.css: neutral graphite + sharp HUD corners + #FF3535 / #0A5EDB->#DB0A2C) */
#app[skin="ROG"] {
	--frpc-radius: 0px;
	--frpc-radius-sm: 2px;
	--frpc-radius-pill: 2px;
	--frpc-panel-bg: rgba(18, 18, 22, 0.90);
	--frpc-accent: #ff3535;
	--frpc-accent-strong: #cf0a2c;
	--frpc-accent-secondary: #00d68f;
	--frpc-accent-soft: rgba(255, 53, 53, 0.12);
	--frpc-accent-border: rgba(255, 53, 53, 0.48);
	--frpc-title-accent: #ff3535;
	--frpc-btn-bg: #9e1b24;
	--frpc-btn-border: #cf2a36;
	--frpc-btn-hover: #b9202b;
	--frpc-btn-text: #ffffff;
	--frpc-switch-on: #cf0a2c;
	--frpc-surface: rgba(255, 255, 255, 0.06);
	--frpc-surface-alt: rgba(0, 0, 0, 0.36);
	--frpc-border: rgba(255, 255, 255, 0.12);
	--frpc-text: #f2f2f2;
	--frpc-muted: #b3b3b3;
	--frpc-input-bg: rgba(12, 12, 15, 0.85);
	--frpc-input-border: rgba(255, 255, 255, 0.18);
	--frpc-input-text: #ffffff;
	--frpc-code-bg: #111114;
	--frpc-code-text: #ebebeb;
	--frpc-ok: #00d68f;
	--frpc-ok-soft: rgba(0, 214, 143, 0.15);
	--frpc-shadow: 0 2px 12px rgba(0, 0, 0, 0.35);
	--frpc-modal-bg: #18181c;
}

/* TS 天选 Theme (Aligned with TX-AX6000 difference.css & softcenter.css: obsidian glass + #2ED9C3 mint-teal) */
#app[skin="TS"],
#app[skin="TX"] {
	--frpc-radius: 4px;
	--frpc-radius-sm: 3px;
	--frpc-radius-pill: 999px;
	--frpc-panel-bg: rgba(12, 16, 20, 0.78);
	--frpc-accent: #2ed9c3;
	--frpc-accent-strong: #158f80;
	--frpc-accent-secondary: #27eed5;
	--frpc-accent-soft: rgba(46, 217, 195, 0.14);
	--frpc-accent-border: rgba(46, 217, 195, 0.45);
	--frpc-title-accent: #2ed9c3;
	--frpc-btn-bg: #158f80;
	--frpc-btn-border: #2ed9c3;
	--frpc-btn-hover: #1ba897;
	--frpc-btn-text: #ffffff;
	--frpc-switch-on: #2ed9c3;
	--frpc-surface: rgba(0, 0, 0, 0.32);
	--frpc-surface-alt: rgba(0, 0, 0, 0.44);
	--frpc-border: rgba(46, 217, 195, 0.24);
	--frpc-text: #eef6f7;
	--frpc-muted: #a6bcc0;
	--frpc-input-bg: rgba(10, 14, 18, 0.82);
	--frpc-input-border: rgba(46, 217, 195, 0.30);
	--frpc-input-text: #f5fbfb;
	--frpc-code-bg: #0c1115;
	--frpc-code-text: #e0f5f2;
	--frpc-ok: #2ed9c3;
	--frpc-ok-soft: rgba(46, 217, 195, 0.16);
	--frpc-shadow: 0 2px 12px rgba(0, 0, 0, 0.30);
	--frpc-modal-bg: #131a20;
}

/* TUF Theme (Aligned with sdn_TUF.css: tactical carbon #1C1C1D + #FF9E1B orange-gold + #00D5FF tech highlight) */
#app[skin="TUF"] {
	--frpc-radius: 0px;
	--frpc-radius-sm: 2px;
	--frpc-radius-pill: 2px;
	--frpc-panel-bg: rgba(22, 22, 24, 0.92);
	--frpc-accent: #ff9e1b;
	--frpc-accent-strong: #d0982c;
	--frpc-accent-secondary: #00d5ff;
	--frpc-accent-soft: rgba(255, 158, 27, 0.14);
	--frpc-accent-border: rgba(255, 158, 27, 0.50);
	--frpc-title-accent: #ff9e1b;
	--frpc-btn-bg: #a87616;
	--frpc-btn-border: #ff9e1b;
	--frpc-btn-hover: #be861b;
	--frpc-btn-text: #ffffff;
	--frpc-switch-on: #ff9e1b;
	--frpc-surface: rgba(84, 86, 90, 0.22);
	--frpc-surface-alt: rgba(28, 28, 29, 0.86);
	--frpc-border: rgba(255, 255, 255, 0.12);
	--frpc-text: #ebebeb;
	--frpc-muted: #b3b3b3;
	--frpc-input-bg: rgba(18, 18, 20, 0.90);
	--frpc-input-border: rgba(255, 255, 255, 0.18);
	--frpc-input-text: #ffffff;
	--frpc-code-bg: #141416;
	--frpc-code-text: #ebebeb;
	--frpc-ok: #00d5ff;
	--frpc-ok-soft: rgba(0, 213, 255, 0.14);
	--frpc-shadow: 0 2px 12px rgba(0, 0, 0, 0.36);
	--frpc-modal-bg: #1c1c1d;
}

/* UI4 Light Theme (Aligned with sdn_WHITE.css & Module_portalbitrate.asp .pb-light) */
#app.frpc-ui-light {
	--frpc-panel-bg: transparent;
	--frpc-accent: #006ce1;
	--frpc-accent-strong: #0058b8;
	--frpc-accent-secondary: #006ce1;
	--frpc-accent-soft: rgba(0, 108, 225, 0.10);
	--frpc-accent-border: rgba(0, 108, 225, 0.36);
	--frpc-title-accent: #006ce1;
	--frpc-btn-bg: #006ce1;
	--frpc-btn-border: #0058b8;
	--frpc-btn-hover: #0058b8;
	--frpc-btn-text: #ffffff;
	--frpc-switch-on: #006ce1;
	--frpc-surface: rgba(255, 255, 255, 0.96);
	--frpc-surface-alt: #f5f7fa;
	--frpc-border: #dcdcdc;
	--frpc-text: #1e293b;
	--frpc-muted: #4d4d4d;
	--frpc-input-bg: #ffffff;
	--frpc-input-border: #cbd5e1;
	--frpc-input-text: #0f172a;
	--frpc-code-bg: #f8fafc;
	--frpc-code-text: #0f172a;
	--frpc-ok: #16a34a;
	--frpc-ok-soft: rgba(22, 163, 74, 0.12);
	--frpc-shadow: 0 2px 10px rgba(15, 23, 42, 0.06);
	--frpc-modal-bg: #ffffff;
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
	background: var(--frpc-panel-bg) !important;
	border: 1px solid rgba(255, 255, 255, 0.08);
}

#app[skin="TUF"] #FormTitle > tbody > tr > td,
#app[skin="TUF"] #FormTitle > tr > td {
	background: var(--frpc-panel-bg) !important;
	border: 1px solid rgba(255, 158, 27, 0.22);
}

#app[skin="TS"] #FormTitle > tbody > tr > td,
#app[skin="TS"] #FormTitle > tr > td,
#app[skin="TX"] #FormTitle > tbody > tr > td,
#app[skin="TX"] #FormTitle > tr > td {
	background: var(--frpc-panel-bg) !important;
	border: 1px solid rgba(46, 217, 195, 0.24);
}

/* ==================== Scoped Base ==================== */
.frpc-wrap,
.frpc-wrap *,
.frpc-modal-mask,
.frpc-modal-mask * {
	box-sizing: border-box;
}

.frpc-wrap {
	padding: 14px 16px 18px;
	color: var(--frpc-text);
	font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", "PingFang SC", "Microsoft YaHei", sans-serif;
	font-size: 13px;
	line-height: 1.5;
	text-align: left;
}

.frpc-wrap b,
.frpc-wrap strong {
	color: var(--frpc-text);
	font-weight: 600;
}

.frpc-wrap code {
	background: var(--frpc-surface-alt);
	color: var(--frpc-accent);
	padding: 1px 5px;
	border-radius: 4px;
	font-family: "JetBrains Mono", Consolas, monospace;
	font-size: 11.5px;
}

.frpc-hidden {
	display: none !important;
}

/* ==================== Header ==================== */
.frpc-header {
	display: flex;
	align-items: center;
	justify-content: space-between;
	gap: 12px;
	padding-bottom: 12px;
	border-bottom: 1px solid var(--frpc-border);
	margin-bottom: 12px;
}

.frpc-title-group {
	display: flex;
	align-items: center;
	flex-wrap: wrap;
	gap: 8px;
}

.frpc-title {
	font-size: 18px;
	font-weight: 700;
	letter-spacing: 0.2px;
	color: var(--frpc-text);
}

.frpc-badge {
	display: inline-flex;
	align-items: center;
	padding: 2px 8px;
	border-radius: var(--frpc-radius-pill);
	font-size: 11px;
	font-weight: 600;
	border: 1px solid var(--frpc-accent-border);
	background: var(--frpc-accent-soft) !important;
	color: var(--frpc-accent) !important;
	white-space: nowrap;
}

.frpc-badge-neutral {
	border-color: var(--frpc-border);
	background: var(--frpc-surface-alt) !important;
	color: var(--frpc-muted) !important;
}

.frpc-badge-link {
	border-color: var(--frpc-border);
	background: var(--frpc-surface-alt) !important;
	color: var(--frpc-muted) !important;
	text-decoration: none;
	cursor: pointer;
	transition: all 0.18s ease;
}

.frpc-badge-link:hover {
	border-color: var(--frpc-accent);
	background: var(--frpc-accent-soft) !important;
	color: var(--frpc-accent) !important;
	text-decoration: none;
}

.frpc-badge-ok {
	border-color: rgba(34, 197, 94, 0.45);
	background: var(--frpc-ok-soft) !important;
	color: var(--frpc-ok) !important;
}

.frpc-badge-warn {
	border-color: rgba(245, 158, 11, 0.45);
	background: var(--frpc-warn-soft) !important;
	color: var(--frpc-warn) !important;
}

.frpc-badge-err {
	border-color: rgba(239, 68, 68, 0.45);
	background: var(--frpc-err-soft) !important;
	color: var(--frpc-err) !important;
}

.frpc-header-actions {
	display: flex;
	align-items: center;
	gap: 8px;
	flex-shrink: 0;
}

/* ==================== Sponsor Strip ==================== */
.frpc-notice {
	display: flex;
	align-items: center;
	justify-content: space-between;
	gap: 10px;
	padding: 8px 12px;
	margin-bottom: 12px;
	border-radius: var(--frpc-radius-sm);
	background: var(--frpc-surface);
	border: 1px solid var(--frpc-border);
	border-left: 3px solid var(--frpc-accent);
	font-size: 12px;
	color: var(--frpc-muted);
}

.frpc-notice a {
	color: var(--frpc-accent);
	font-weight: 600;
	text-decoration: none;
}

.frpc-notice a:hover {
	text-decoration: underline;
}

/* ==================== Cards (Native Theme Signatures) ==================== */
.frpc-card {
	background: var(--frpc-surface);
	border: 1px solid var(--frpc-border);
	border-radius: var(--frpc-radius);
	padding: 14px 16px;
	margin-bottom: 12px;
	box-shadow: var(--frpc-shadow);
}

/* ROG HUD 4-corner reticle brackets (from sdn_ROG.css) */
#app[skin="ROG"] .frpc-card {
	background:
		linear-gradient(to left, rgba(255,255,255,0.75), rgba(255,255,255,0.75)) left top no-repeat,
		linear-gradient(to bottom, rgba(255,255,255,0.75), rgba(255,255,255,0.75)) left top no-repeat,
		linear-gradient(to left, rgba(255,255,255,0.75), rgba(255,255,255,0.75)) right top no-repeat,
		linear-gradient(to bottom, rgba(255,255,255,0.75), rgba(255,255,255,0.75)) right top no-repeat,
		linear-gradient(to left, rgba(255,255,255,0.75), rgba(255,255,255,0.75)) left bottom no-repeat,
		linear-gradient(to bottom, rgba(255,255,255,0.75), rgba(255,255,255,0.75)) left bottom no-repeat,
		linear-gradient(to left, rgba(255,255,255,0.75), rgba(255,255,255,0.75)) right bottom no-repeat,
		linear-gradient(to bottom, rgba(255,255,255,0.75), rgba(255,255,255,0.75)) right bottom no-repeat,
		var(--frpc-surface);
	background-size: 1px 6px, 6px 1px, 1px 6px, 6px 1px, 1px 6px, 6px 1px, 1px 6px, 6px 1px, 100% 100%;
	border-color: rgba(255, 255, 255, 0.08);
}

#app[skin="ROG"] .frpc-card-hero {
	background:
		linear-gradient(to left, #ff3535, #ff3535) left top no-repeat,
		linear-gradient(to bottom, #ff3535, #ff3535) left top no-repeat,
		linear-gradient(to left, #ff3535, #ff3535) right top no-repeat,
		linear-gradient(to bottom, #ff3535, #ff3535) right top no-repeat,
		linear-gradient(to left, #ff3535, #ff3535) left bottom no-repeat,
		linear-gradient(to bottom, #ff3535, #ff3535) left bottom no-repeat,
		linear-gradient(to left, #ff3535, #ff3535) right bottom no-repeat,
		linear-gradient(to bottom, #ff3535, #ff3535) right bottom no-repeat,
		var(--frpc-surface);
	background-size: 1px 7px, 7px 1px, 1px 7px, 7px 1px, 1px 7px, 7px 1px, 1px 7px, 7px 1px, 100% 100%;
	border-color: rgba(255, 53, 53, 0.24);
}

/* TUF Tactical 4-corner amber brackets (from sdn_TUF.css) */
#app[skin="TUF"] .frpc-card {
	background:
		linear-gradient(to left, #ff9e1b, #ff9e1b) left top no-repeat,
		linear-gradient(to bottom, #ff9e1b, #ff9e1b) left top no-repeat,
		linear-gradient(to left, #ff9e1b, #ff9e1b) right top no-repeat,
		linear-gradient(to bottom, #ff9e1b, #ff9e1b) right top no-repeat,
		linear-gradient(to left, #ff9e1b, #ff9e1b) left bottom no-repeat,
		linear-gradient(to bottom, #ff9e1b, #ff9e1b) left bottom no-repeat,
		linear-gradient(to left, #ff9e1b, #ff9e1b) right bottom no-repeat,
		linear-gradient(to bottom, #ff9e1b, #ff9e1b) right bottom no-repeat,
		var(--frpc-surface);
	background-size: 1px 6px, 6px 1px, 1px 6px, 6px 1px, 1px 6px, 6px 1px, 1px 6px, 6px 1px, 100% 100%;
	border-color: rgba(255, 255, 255, 0.10);
}

#app[skin="TUF"] .frpc-card-hero {
	border-color: rgba(255, 158, 27, 0.36);
}

/* TS 天选 crisp mint-teal top accent */
#app[skin="TS"] .frpc-card-hero,
#app[skin="TX"] .frpc-card-hero {
	border-color: rgba(46, 217, 195, 0.42);
	box-shadow: inset 0 2px 0 0 #2ed9c3, var(--frpc-shadow);
}

.frpc-card-head {
	display: flex;
	align-items: center;
	justify-content: space-between;
	gap: 10px;
	margin-bottom: 12px;
	padding-bottom: 8px;
	border-bottom: 1px solid var(--frpc-border);
}

.frpc-card-title {
	font-size: 13.5px;
	font-weight: 700;
	color: var(--frpc-title-accent);
	display: flex;
	align-items: center;
	gap: 8px;
}

.frpc-card-title:before {
	content: "";
	display: inline-block;
	width: 3px;
	height: 14px;
	background: var(--frpc-accent);
	border-radius: 1px;
	flex-shrink: 0;
}

.frpc-card-sub {
	font-size: 11px;
	color: var(--frpc-muted);
	font-weight: 400;
}

/* ==================== Status Hero ==================== */
.frpc-status-top {
	display: flex;
	align-items: center;
	justify-content: space-between;
	gap: 14px;
	flex-wrap: wrap;
}

.frpc-status-main {
	display: flex;
	align-items: center;
	gap: 10px;
	min-width: 0;
}

.frpc-dot {
	width: 11px;
	height: 11px;
	border-radius: 50%;
	background: #64748b !important;
	flex-shrink: 0;
	transition: all 0.25s ease;
}

.frpc-dot.running {
	background: var(--frpc-ok) !important;
	box-shadow: 0 0 0 4px rgba(34, 197, 94, 0.24);
}

.frpc-status-text-wrap {
	display: flex;
	flex-direction: column;
	gap: 2px;
}

.frpc-status-line {
	font-size: 14px;
	font-weight: 600;
	color: var(--frpc-text);
}

.frpc-status-meta {
	font-size: 12px;
	color: var(--frpc-muted);
	display: flex;
	flex-wrap: wrap;
	align-items: center;
	gap: 8px;
}

.frpc-master-switch {
	display: inline-flex;
	align-items: center;
	gap: 10px;
	padding: 6px 12px;
	border-radius: var(--frpc-radius-pill);
	background: var(--frpc-surface-alt);
	border: 1px solid var(--frpc-border);
	cursor: pointer;
	user-select: none;
}

.frpc-master-switch-label {
	font-size: 13px;
	font-weight: 600;
	color: var(--frpc-text);
}

/* Modern Pill Switch */
.frpc-switch {
	position: relative;
	display: inline-block;
	width: 42px;
	height: 22px;
	flex-shrink: 0;
}

.frpc-switch input {
	opacity: 0;
	width: 0;
	height: 0;
	position: absolute;
}

.frpc-slider {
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

.frpc-slider:before {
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

.frpc-switch input:checked + .frpc-slider {
	background: var(--frpc-switch-on) !important;
	border-color: var(--frpc-accent);
}

.frpc-switch input:checked + .frpc-slider:before {
	transform: translateX(20px);
}

.frpc-switch-sm {
	width: 34px;
	height: 18px;
}

.frpc-switch-sm .frpc-slider:before {
	width: 12px;
	height: 12px;
	left: 2px;
	bottom: 2px;
}

.frpc-switch-sm input:checked + .frpc-slider:before {
	transform: translateX(16px);
}

.frpc-status-bottom {
	margin-top: 12px;
	padding-top: 10px;
	border-top: 1px dashed var(--frpc-border);
	display: flex;
	align-items: center;
	justify-content: space-between;
	gap: 10px;
	flex-wrap: wrap;
}

.frpc-cron-inline {
	display: inline-flex;
	align-items: center;
	gap: 6px;
	font-size: 12px;
	color: var(--frpc-muted);
	flex-wrap: wrap;
}

.frpc-quick-actions {
	display: flex;
	align-items: center;
	gap: 6px;
	flex-wrap: wrap;
}

/* ==================== Buttons ==================== */
.frpc-btn {
	display: inline-flex;
	align-items: center;
	justify-content: center;
	gap: 5px;
	padding: 6px 12px;
	border-radius: var(--frpc-radius-sm);
	border: 1px solid var(--frpc-border);
	background: rgba(255, 255, 255, 0.07);
	color: var(--frpc-text) !important;
	font-size: 12px;
	font-weight: 500;
	cursor: pointer;
	text-decoration: none;
	transition: all 0.18s ease;
	line-height: 1.3;
	white-space: nowrap;
}

#app.frpc-ui-light .frpc-btn {
	background: rgba(15, 23, 42, 0.05);
}

.frpc-btn:hover {
	border-color: var(--frpc-accent-border);
	background: var(--frpc-accent-soft);
	color: var(--frpc-accent) !important;
}

.frpc-btn-primary {
	border: 1px solid var(--frpc-btn-border);
	background: var(--frpc-btn-bg);
	color: var(--frpc-btn-text) !important;
	font-weight: 600;
	padding: 8px 22px;
	font-size: 13px;
}

.frpc-btn-primary:hover {
	border-color: var(--frpc-accent);
	background: var(--frpc-btn-hover);
	color: var(--frpc-btn-text) !important;
	transform: translateY(-1px);
}

.frpc-btn-secondary {
	padding: 8px 16px;
	font-size: 13px;
}

.frpc-btn-back {
	height: 32px;
	padding: 0 16px;
	font-size: 12.5px;
	font-weight: 500;
}

.frpc-btn-sm {
	padding: 4px 9px;
	font-size: 11px;
}

.frpc-btn-danger:hover {
	border-color: rgba(239, 68, 68, 0.5);
	background: var(--frpc-err-soft);
	color: var(--frpc-err) !important;
}

/* ==================== Segmented Mode Tabs ==================== */
.frpc-tabs {
	display: flex;
	align-items: stretch;
	gap: 8px;
	margin-bottom: 12px;
}

.frpc-tab-btn {
	flex: 1;
	display: flex;
	align-items: center;
	justify-content: center;
	gap: 8px;
	padding: 10px 14px;
	border-radius: var(--frpc-radius);
	border: 1px solid var(--frpc-border);
	background: var(--frpc-surface);
	color: var(--frpc-muted);
	font-size: 13px;
	font-weight: 600;
	cursor: pointer;
	transition: all 0.2s ease;
}

.frpc-tab-btn:hover {
	color: var(--frpc-text);
	border-color: var(--frpc-accent-border);
}

.frpc-tab-btn.is-active {
	background: var(--frpc-accent-soft) !important;
	border-color: var(--frpc-accent) !important;
	color: var(--frpc-text) !important;
	box-shadow: inset 0 0 0 1px var(--frpc-accent-border);
}

/* ROG signature blue->red gradient active tab (from sdn_ROG.css) */
#app[skin="ROG"] .frpc-tab-btn.is-active {
	background: linear-gradient(90deg, rgba(10, 94, 219, 0.20) 0%, rgba(219, 10, 44, 0.22) 100%) !important;
	border: 1px solid transparent !important;
	border-image: linear-gradient(88.88deg, #0a5edb 20%, #db0a2c 86%) 1 !important;
	box-shadow: none;
}

/* TUF signature crisp #FF9E1B outline active tab (from sdn_TUF.css) */
#app[skin="TUF"] .frpc-tab-btn.is-active {
	background: #1c1c1d !important;
	border-color: #ff9e1b !important;
	box-shadow: inset 3px 0 0 0 #ff9e1b;
}

/* TS 天选 signature #27EED5 left bar active tab (from difference.css) */
#app[skin="TS"] .frpc-tab-btn.is-active,
#app[skin="TX"] .frpc-tab-btn.is-active {
	background: linear-gradient(180deg, rgba(138, 175, 172, 0.22) 0%, rgba(75, 99, 140, 0.24) 100%) !important;
	border-color: #2ed9c3 !important;
	box-shadow: inset 3px 0 0 0 #27eed5;
}

.frpc-mode-banner {
	padding: 8px 12px;
	margin-bottom: 12px;
	border-radius: var(--frpc-radius-sm);
	background: var(--frpc-warn-soft);
	border: 1px solid rgba(245, 158, 11, 0.42);
	color: var(--frpc-text);
	font-size: 12px;
	display: flex;
	align-items: center;
	justify-content: space-between;
	gap: 10px;
}

/* ==================== Form Grid ==================== */
.frpc-grid {
	display: grid;
	grid-template-columns: repeat(2, minmax(0, 1fr));
	gap: 12px 16px;
}

.frpc-field {
	display: flex;
	flex-direction: column;
	gap: 4px;
	min-width: 0;
}

.frpc-field-full {
	grid-column: 1 / -1;
}

.frpc-label {
	font-size: 12px;
	font-weight: 600;
	color: var(--frpc-text);
	display: flex;
	align-items: center;
	justify-content: space-between;
	gap: 6px;
}

.frpc-hint {
	font-size: 11px;
	color: var(--frpc-muted);
	font-weight: 400;
}

.frpc-input,
.frpc-select {
	width: 100%;
	height: 32px;
	padding: 0 10px;
	border-radius: var(--frpc-radius-sm);
	border: 1px solid var(--frpc-input-border);
	background: var(--frpc-input-bg);
	color: var(--frpc-input-text);
	font-size: 12.5px;
	outline: none;
	transition: border-color 0.18s ease, box-shadow 0.18s ease;
}

.frpc-input:focus,
.frpc-select:focus {
	border-color: var(--frpc-accent);
	box-shadow: 0 0 0 2px var(--frpc-accent-soft);
}

.frpc-input:disabled,
.frpc-select:disabled {
	opacity: 0.48;
	cursor: not-allowed;
}

.frpc-select option {
	background: #1b262c;
	color: #f8fafc;
}

#app.frpc-ui-light .frpc-select option {
	background: #ffffff;
	color: #0f172a;
}

.frpc-input-xs {
	width: 56px;
	height: 26px;
	padding: 0 6px;
	text-align: center;
}

.frpc-select-xs {
	width: 72px;
	height: 26px;
	padding: 0 6px;
}

.frpc-input-group {
	display: flex;
	align-items: center;
	gap: 6px;
}

.frpc-input-group .frpc-input {
	flex: 1;
	min-width: 0;
}

/* ==================== Proxy Rule Editor & Table ==================== */
.frpc-presets {
	display: flex;
	align-items: center;
	gap: 6px;
	flex-wrap: wrap;
}

.frpc-rule-editor {
	background: var(--frpc-surface-alt);
	border: 1px solid var(--frpc-border);
	border-radius: var(--frpc-radius-sm);
	padding: 12px;
	margin-bottom: 12px;
}

.frpc-rule-editor.editing {
	border-color: var(--frpc-accent);
	box-shadow: 0 0 0 1px var(--frpc-accent-border);
}

.frpc-editor-grid {
	display: grid;
	grid-template-columns: 95px 1fr 1.35fr 1fr 78px 78px;
	gap: 8px;
	align-items: end;
}

.frpc-editor-bar {
	display: flex;
	align-items: center;
	justify-content: space-between;
	gap: 10px;
	margin-top: 10px;
	padding-top: 8px;
	border-top: 1px dashed var(--frpc-border);
	flex-wrap: wrap;
}

.frpc-check-group {
	display: flex;
	align-items: center;
	gap: 14px;
	flex-wrap: wrap;
}

.frpc-check-label {
	display: inline-flex;
	align-items: center;
	gap: 5px;
	font-size: 12px;
	color: var(--frpc-text);
	cursor: pointer;
	user-select: none;
}

.frpc-check-label input[type="checkbox"] {
	accent-color: var(--frpc-accent-strong);
	cursor: pointer;
}

.frpc-table-wrap {
	width: 100%;
	overflow-x: auto;
	border: 1px solid var(--frpc-border);
	border-radius: var(--frpc-radius-sm);
}

.frpc-table {
	width: 100%;
	border-collapse: collapse;
	font-size: 12px;
}

.frpc-table th {
	background: var(--frpc-surface-alt);
	color: var(--frpc-muted);
	font-weight: 600;
	text-align: left;
	padding: 8px 6px;
	border-bottom: 1px solid var(--frpc-border);
	white-space: nowrap;
}

.frpc-table td {
	padding: 8px 6px;
	border-bottom: 1px solid var(--frpc-border);
	color: var(--frpc-text);
	vertical-align: middle;
	word-break: break-word;
}

.frpc-nowrap {
	white-space: nowrap !important;
	word-break: normal !important;
}

.frpc-table tbody tr:last-child td {
	border-bottom: none;
}

.frpc-table tbody tr:hover {
	background: var(--frpc-accent-soft);
}

.frpc-table tbody tr.is-disabled {
	opacity: 0.56;
}

.frpc-proto-pill {
	display: inline-block;
	padding: 1px 6px;
	border-radius: var(--frpc-radius-sm);
	font-size: 11px;
	font-weight: 700;
	text-transform: uppercase;
	white-space: nowrap;
	background: var(--frpc-accent-soft) !important;
	color: var(--frpc-accent-secondary) !important;
	border: 1px solid var(--frpc-accent-border);
}

#app[skin="TUF"] .frpc-proto-pill {
	background: rgba(0, 213, 255, 0.12) !important;
	border-color: rgba(0, 213, 255, 0.42);
}

.frpc-rule-link {
	color: var(--frpc-accent);
	text-decoration: underline;
	cursor: pointer;
	font-weight: 600;
}

.frpc-empty-row td {
	text-align: center;
	padding: 20px 12px;
	color: var(--frpc-muted);
}

/* ==================== Custom Code Editor ==================== */
.frpc-custom-toolbar {
	display: flex;
	align-items: center;
	justify-content: space-between;
	gap: 10px;
	flex-wrap: wrap;
	margin-bottom: 10px;
}

.frpc-code-editor {
	width: 100%;
	min-height: 240px;
	max-height: 500px;
	padding: 12px;
	border-radius: var(--frpc-radius-sm);
	border: 1px solid var(--frpc-input-border);
	background: var(--frpc-code-bg);
	color: var(--frpc-code-text);
	font-family: "JetBrains Mono", "Fira Code", Consolas, "Lucida Console", monospace;
	font-size: 12px;
	line-height: 1.55;
	resize: vertical;
	outline: none;
	white-space: pre;
	overflow: auto;
	tab-size: 2;
}

/* Sleek custom scrollbars for code editor, modals & tables */
.frpc-code-editor::-webkit-scrollbar,
.frpc-modal-textarea::-webkit-scrollbar,
.frpc-table-wrap::-webkit-scrollbar {
	width: 6px;
	height: 6px;
}

.frpc-code-editor::-webkit-scrollbar-track,
.frpc-modal-textarea::-webkit-scrollbar-track,
.frpc-table-wrap::-webkit-scrollbar-track {
	background: transparent;
}

.frpc-code-editor::-webkit-scrollbar-thumb,
.frpc-modal-textarea::-webkit-scrollbar-thumb,
.frpc-table-wrap::-webkit-scrollbar-thumb {
	background: rgba(255, 255, 255, 0.18);
	border-radius: 3px;
}

.frpc-code-editor::-webkit-scrollbar-thumb:hover,
.frpc-modal-textarea::-webkit-scrollbar-thumb:hover,
.frpc-table-wrap::-webkit-scrollbar-thumb:hover {
	background: var(--frpc-accent-border);
}

.frpc-code-editor::-webkit-scrollbar-corner,
.frpc-modal-textarea::-webkit-scrollbar-corner,
.frpc-table-wrap::-webkit-scrollbar-corner {
	background: transparent;
}

#app.frpc-ui-light .frpc-code-editor::-webkit-scrollbar-thumb,
#app.frpc-ui-light .frpc-modal-textarea::-webkit-scrollbar-thumb,
#app.frpc-ui-light .frpc-table-wrap::-webkit-scrollbar-thumb {
	background: rgba(15, 23, 42, 0.20);
}

#app.frpc-ui-light .frpc-code-editor::-webkit-scrollbar-thumb:hover,
#app.frpc-ui-light .frpc-modal-textarea::-webkit-scrollbar-thumb:hover,
#app.frpc-ui-light .frpc-table-wrap::-webkit-scrollbar-thumb:hover {
	background: rgba(15, 23, 42, 0.42);
}

@supports not selector(::-webkit-scrollbar) {
	.frpc-code-editor,
	.frpc-modal-textarea,
	.frpc-table-wrap {
		scrollbar-width: thin;
		scrollbar-color: rgba(255, 255, 255, 0.22) transparent;
	}
}

.frpc-code-editor:focus {
	border-color: var(--frpc-accent);
	box-shadow: 0 0 0 2px var(--frpc-accent-soft);
}

/* ==================== Footer Action Bar ==================== */
.frpc-footer-bar {
	display: flex;
	align-items: center;
	justify-content: center;
	gap: 12px;
	margin-top: 14px;
	padding-top: 12px;
	border-top: 1px solid var(--frpc-border);
	flex-wrap: wrap;
}

/* ==================== Modals ==================== */
.frpc-modal-mask {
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

.frpc-modal {
	width: 720px;
	max-width: 96vw;
	max-height: 88vh;
	display: flex;
	flex-direction: column;
	background: var(--frpc-modal-bg);
	border: 1px solid var(--frpc-accent-border);
	border-radius: var(--frpc-radius);
	box-shadow: 0 18px 48px rgba(0, 0, 0, 0.55);
	color: var(--frpc-text);
	overflow: hidden;
}

#app[skin="ROG"] .frpc-modal {
	border: 1px solid transparent;
	border-image: linear-gradient(88.88deg, #0a5edb 20%, #db0a2c 86%) 1;
}

#app[skin="TUF"] .frpc-modal {
	border-color: #ff9e1b;
}

#app[skin="TS"] .frpc-modal,
#app[skin="TX"] .frpc-modal {
	border-color: #2ed9c3;
}

.frpc-modal-head {
	display: flex;
	align-items: center;
	justify-content: space-between;
	gap: 10px;
	padding: 12px 16px;
	border-bottom: 1px solid var(--frpc-border);
	background: var(--frpc-surface-alt);
}

.frpc-modal-title {
	font-size: 14px;
	font-weight: 700;
	display: flex;
	align-items: center;
	gap: 8px;
}

.frpc-modal-close {
	width: 28px;
	height: 28px;
	border-radius: 6px;
	border: 1px solid var(--frpc-border);
	background: transparent;
	color: var(--frpc-muted);
	font-size: 16px;
	line-height: 1;
	cursor: pointer;
}

.frpc-modal-close:hover {
	color: var(--frpc-text);
	border-color: var(--frpc-accent-border);
}

.frpc-modal-body {
	padding: 14px 16px;
	display: flex;
	flex-direction: column;
	gap: 8px;
	flex: 1;
	min-height: 0;
}

.frpc-modal-note {
	font-size: 12px;
	color: var(--frpc-muted);
}

.frpc-modal-textarea {
	width: 100%;
	height: 360px;
	max-height: 55vh;
	padding: 10px 12px;
	border-radius: 8px;
	border: 1px solid var(--frpc-input-border);
	background: var(--frpc-code-bg);
	color: var(--frpc-code-text);
	font-family: "JetBrains Mono", Consolas, "Lucida Console", monospace;
	font-size: 11.5px;
	line-height: 1.5;
	resize: none;
	outline: none;
	white-space: pre-wrap;
	word-break: break-word;
	overflow: auto;
}

.frpc-modal-foot {
	display: flex;
	align-items: center;
	justify-content: flex-end;
	gap: 8px;
	padding: 10px 16px;
	border-top: 1px solid var(--frpc-border);
	background: var(--frpc-surface-alt);
	flex-wrap: wrap;
}

/* Toast */
.frpc-toast {
	position: fixed;
	bottom: 24px;
	right: 24px;
	z-index: 10050;
	padding: 9px 15px;
	border-radius: 8px;
	background: var(--frpc-modal-bg);
	border: 1px solid var(--frpc-accent);
	color: var(--frpc-text);
	font-size: 12.5px;
	font-weight: 500;
	box-shadow: 0 10px 28px rgba(0, 0, 0, 0.45);
	transition: opacity 0.25s ease;
}
</style>
<script type="text/javascript">
var db_frpc = {};
var frpc_status_data = {};
var node_max = 0;
var editing_node_id = null;
var active_tab = "simple";
var status_timer = null;
var submit_poll_timer = null;
var submit_poll_tries = 0;
var submit_countdown_timer = null;
var submit_countdown = -1;
var current_viewer_mode = "";
var current_viewer_filename = "frpc.txt";
var toast_timer = null;

var ROUTER_HTTPS_PORT = '<% nvram_get("https_lanport"); %>' || "8443";
var ROUTER_SSH_PORT = '<% nvram_get("sshd_port"); %>' || "22";
var ROUTER_NAME = '<% nvram_get("computer_name"); %>' || "router";
var ROUTER_LAN_IP = '<% nvram_get("lan_ipaddr"); %>' || "192.168.50.1";

var PARAMS_INPUT = [
	"frpc_common_cron_time",
	"frpc_common_cron_hour_min",
	"frpc_common_server_addr",
	"frpc_common_server_port",
	"frpc_common_protocol",
	"frpc_common_tcp_mux",
	"frpc_common_wire_protocol",
	"frpc_common_tls_enable",
	"frpc_common_client_id",
	"frpc_common_pool_count",
	"frpc_common_privilege_token",
	"frpc_common_vhost_http_port",
	"frpc_common_vhost_https_port",
	"frpc_common_user",
	"frpc_common_log_file",
	"frpc_common_log_level",
	"frpc_common_log_max_days"
];
var PARAMS_CHECK = ["frpc_enable", "frpc_customize_conf"];
var PARAMS_BASE64 = ["frpc_config"];
var NODE_BASE_FIELDS = [
	"proto_node",
	"subname_node",
	"subdomain_node",
	"localhost_node",
	"localport_node",
	"remoteport_node",
	"encryption_node",
	"gzip_node"
];

function menu_hook(title, tab) {
	tabtitle[tabtitle.length - 1] = new Array("", "Frpc 内网穿透");
	tablink[tablink.length - 1] = new Array("", "Module_frpc.asp");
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
			app.classList.add("frpc-ui-light");
			return;
		}
		var target = document.querySelector("#FormTitle td") || document.body;
		var bg = window.getComputedStyle(target).backgroundColor;
		var rgb = parseRgb(bg) || parseRgb(window.getComputedStyle(document.body).backgroundColor);
		if (rgb) {
			var lum = 0.299 * rgb[0] + 0.587 * rgb[1] + 0.114 * rgb[2];
			if (lum > 155) {
				app.classList.add("frpc-ui-light");
			} else {
				app.classList.remove("frpc-ui-light");
			}
		}
	} catch (e) {}
}

function escHtml(s) {
	if (s === null || typeof s === "undefined") return "";
	return String(s)
		.replace(/&/g, "&amp;")
		.replace(/</g, "&lt;")
		.replace(/>/g, "&gt;")
		.replace(/"/g, "&quot;")
		.replace(/'/g, "&#39;");
}

function showToast(msg) {
	var el = E("frpc_toast");
	if (!el) return;
	el.textContent = msg;
	el.classList.remove("frpc-hidden");
	if (toast_timer) clearTimeout(toast_timer);
	toast_timer = setTimeout(function() {
		el.classList.add("frpc-hidden");
	}, 2600);
}

function initial() {
	set_skin();
	show_menu(menu_hook);
	setTimeout(applyThemeContrast, 60);

	get_dbus_data(true);
	get_status();

	$("#frpc_common_log_file").on("change", update_log_rows);
	$("#frpc_customize_conf").on("change", function() {
		update_mode_indicators();
		if (E("frpc_customize_conf").checked) {
			switch_tab("custom");
		}
	});
	$("#frpc_config").on("input", function() {
		update_custom_format_badge();
		autosize_frpc_config();
	});
	$("#frpc_config").on("keydown", function(e) {
		if (e.key === "Tab") {
			e.preventDefault();
			var start = this.selectionStart;
			var end = this.selectionEnd;
			this.value = this.value.substring(0, start) + "  " + this.value.substring(end);
			this.selectionStart = this.selectionEnd = start + 2;
		}
	});

	proto_onchange();
}

function get_dbus_data(initTab) {
	$.ajax({
		type: "GET",
		url: "/_api/frpc",
		dataType: "json",
		cache: false,
		async: false,
		success: function(data) {
			db_frpc = (data && data.result && data.result[0]) ? data.result[0] : {};
			conf2obj();
			if (initTab) {
				var isCustom = (db_frpc["frpc_customize_conf"] == "1");
				switch_tab(isCustom ? "custom" : "simple");
			}
		}
	});
}

function conf2obj() {
	var defaults = {
		frpc_common_cron_time: "30",
		frpc_common_cron_hour_min: "min",
		frpc_common_protocol: "tcp",
		frpc_common_tcp_mux: "true",
		frpc_common_wire_protocol: "",
		frpc_common_tls_enable: "",
		frpc_common_log_file: "/dev/null",
		frpc_common_log_level: "info",
		frpc_common_log_max_days: "3"
	};

	for (var i = 0; i < PARAMS_INPUT.length; i++) {
		var key = PARAMS_INPUT[i];
		var el = E(key);
		if (!el) continue;
		if (typeof db_frpc[key] !== "undefined" && db_frpc[key] !== "") {
			el.value = db_frpc[key];
		} else if (typeof defaults[key] !== "undefined") {
			el.value = defaults[key];
		} else {
			el.value = "";
		}
	}

	for (var j = 0; j < PARAMS_CHECK.length; j++) {
		var ckey = PARAMS_CHECK[j];
		var cel = E(ckey);
		if (!cel) continue;
		cel.checked = (db_frpc[ckey] == "1");
	}

	for (var k = 0; k < PARAMS_BASE64.length; k++) {
		var bkey = PARAMS_BASE64[k];
		var bel = E(bkey);
		if (!bel) continue;
		if (db_frpc[bkey]) {
			try {
				bel.value = Base64.decode(db_frpc[bkey]);
			} catch (e) {
				bel.value = "";
			}
		} else {
			bel.value = "";
		}
	}

	if (db_frpc["frpc_version"]) {
		E("frpc_plugin_ver_badge").textContent = "插件 v" + db_frpc["frpc_version"];
	}
	if (db_frpc["frpc_client_version"]) {
		E("frpc_bin_ver_badge").textContent = "核心 " + db_frpc["frpc_client_version"];
	}

	render_rules_table();
	update_log_rows();
	update_mode_indicators();
	update_custom_format_badge();
	autosize_frpc_config();
}

function update_log_rows() {
	var lf = E("frpc_common_log_file") ? E("frpc_common_log_file").value : "/dev/null";
	var hide = (lf === "/dev/null");
	E("frpc_log_level_field").classList.toggle("frpc-hidden", hide);
	E("frpc_log_days_field").classList.toggle("frpc-hidden", hide);
}

function switch_tab(tab) {
	active_tab = (tab === "custom") ? "custom" : "simple";
	E("tab_simple").classList.toggle("is-active", active_tab === "simple");
	E("tab_custom").classList.toggle("is-active", active_tab === "custom");
	E("panel_simple").classList.toggle("frpc-hidden", active_tab !== "simple");
	E("panel_custom").classList.toggle("frpc-hidden", active_tab !== "custom");
	update_mode_indicators();
	if (active_tab === "custom") {
		setTimeout(autosize_frpc_config, 30);
	}
}

function update_mode_indicators() {
	var isCustom = E("frpc_customize_conf") && E("frpc_customize_conf").checked;
	E("tab_simple_tag").classList.toggle("frpc-hidden", isCustom);
	E("tab_custom_tag").classList.toggle("frpc-hidden", !isCustom);
	E("simple_override_banner").classList.toggle("frpc-hidden", !(isCustom && active_tab === "simple"));
	E("custom_preview_banner").classList.toggle("frpc-hidden", !(!isCustom && active_tab === "custom"));
}

function enableCustomModeNow() {
	E("frpc_customize_conf").checked = true;
	update_mode_indicators();
	showToast("已切换为自定义配置模式，点击下方「保存并应用」生效");
}

function disableCustomModeNow() {
	E("frpc_customize_conf").checked = false;
	update_mode_indicators();
	showToast("已切换为简单设置模式，点击下方「保存并应用」生效");
}

function detectFormatClient(text) {
	var s = (text || "").replace(/\r/g, "");
	if (!s.trim()) return "未填写";
	if (/^\s*\[common\]\s*$/m.test(s)) return "INI";
	if (/^\s*server_addr\s*=/m.test(s) && !/^\s*(serverAddr|\[\[proxies\]\])/m.test(s)) return "INI";
	var firstLine = "";
	var lines = s.split("\n");
	for (var i = 0; i < lines.length; i++) {
		var ln = lines[i].trim();
		if (ln && ln.charAt(0) !== "#") {
			firstLine = ln;
			break;
		}
	}
	if (firstLine.charAt(0) === "{") return "JSON";
	if (/^\s*serverAddr\s*:/m.test(s) && !/^\s*serverAddr\s*=/m.test(s)) return "YAML";
	return "TOML";
}

function update_custom_format_badge() {
	var el = E("frpc_config");
	var badge = E("frpc_custom_fmt_badge");
	if (!el || !badge) return;
	var fmt = detectFormatClient(el.value);
	badge.textContent = "自动识别格式：" + fmt;
}

function autosize_frpc_config() {
	try {
		var el = E("frpc_config");
		if (!el) return;
		el.style.height = "auto";
		var need = el.scrollHeight + 4;
		var minH = 240;
		var maxH = 500;
		if (need < minH) {
			el.style.height = minH + "px";
			el.style.overflowY = "hidden";
		} else if (need > maxH) {
			el.style.height = maxH + "px";
			el.style.overflowY = "auto";
		} else {
			el.style.height = need + "px";
			el.style.overflowY = "hidden";
		}
	} catch (e) {}
}

function toggleTokenVisibility() {
	var inp = E("frpc_common_privilege_token");
	var btn = E("frpc_token_toggle_btn");
	if (!inp || !btn) return;
	if (inp.type === "password") {
		inp.type = "text";
		btn.textContent = "隐藏";
	} else {
		inp.type = "password";
		btn.textContent = "显示";
	}
}

/* ==================== Status Polling ==================== */
function get_status() {
	if (status_timer) {
		clearTimeout(status_timer);
		status_timer = null;
	}
	var postData = {
		"id": parseInt(Math.random() * 100000000, 10),
		"method": "frpc_status.sh",
		"params": [],
		"fields": ""
	};
	$.ajax({
		type: "POST",
		cache: false,
		url: "/_api/",
		data: JSON.stringify(postData),
		dataType: "json",
		success: function(response) {
			fetch_status_json(response && response.result ? response.result : "");
			status_timer = setTimeout(get_status, 10000);
		},
		error: function() {
			status_timer = setTimeout(get_status, 6000);
		}
	});
}

function fetch_status_json(fallbackText) {
	$.ajax({
		type: "GET",
		url: "/_temp/frpc_status.json",
		cache: false,
		dataType: "json",
		success: function(st) {
			frpc_status_data = st || {};
			render_status(st, fallbackText);
		},
		error: function() {
			E("frpc_status_text").textContent = fallbackText || "状态获取失败";
		}
	});
}

function render_status(st, fallbackText) {
	var dot = E("frpc_status_dot");
	var line = E("frpc_status_text");
	var meta = E("frpc_status_meta");
	var visitorBtn = E("frpc_visitor_btn");

	if (!st) {
		line.textContent = fallbackText || "状态未知";
		return;
	}

	if (st.plugin_version) {
		E("frpc_plugin_ver_badge").textContent = "插件 v" + st.plugin_version;
	}
	if (st.bin_version) {
		E("frpc_bin_ver_badge").textContent = "核心 " + st.bin_version;
	}

	if (st.running) {
		dot.classList.add("running");
		var memStr = "";
		if (st.mem_kb && st.mem_kb > 0) {
			memStr = " · 内存 " + (st.mem_kb / 1024).toFixed(1) + " MB";
		}
		line.textContent = "运行中 · PID " + st.pid + memStr;
	} else {
		dot.classList.remove("running");
		line.textContent = "未运行";
	}

	var modeText = (st.mode === "custom") ? "自定义模式" : "简单模式";
	var fmtText = st.conf_format ? (" · " + st.conf_format) : "";
	var parts = [];
	parts.push('<span class="frpc-badge frpc-badge-neutral">' + escHtml(modeText + fmtText) + '</span>');
	if (st.mode !== "custom" && st.server_addr) {
		var srv = st.server_addr + (st.server_port ? (":" + st.server_port) : "");
		var protoInfo = st.protocol || "tcp";
		if (st.wire_protocol) protoInfo += " / wire-" + st.wire_protocol;
		parts.push('<span>服务端：' + escHtml(srv) + ' (' + escHtml(protoInfo) + ')</span>');
	} else if (st.conf_name) {
		parts.push('<span>配置文件：/tmp/upload/' + escHtml(st.conf_name) + '</span>');
	}
	meta.innerHTML = parts.join("");

	if (visitorBtn) {
		visitorBtn.classList.toggle("frpc-hidden", !st.has_visitor);
	}
}

/* ==================== Proxy Rules CRUD ==================== */
function getAllConfigs() {
	var ids = {};
	for (var field in db_frpc) {
		if (!db_frpc.hasOwnProperty(field)) continue;
		if (field.indexOf("frpc_localhost_node_") === 0) {
			var idStr = field.substring("frpc_localhost_node_".length);
			if (/^\d+$/.test(idStr)) {
				ids[idStr] = true;
			}
		}
	}

	var list = [];
	for (var id in ids) {
		if (!ids.hasOwnProperty(id)) continue;
		var obj = { node: id };
		var valid = true;
		for (var i = 0; i < NODE_BASE_FIELDS.length; i++) {
			var k = "frpc_" + NODE_BASE_FIELDS[i] + "_" + id;
			if (typeof db_frpc[k] === "undefined" || db_frpc[k] === "") {
				if (NODE_BASE_FIELDS[i] === "subname_node" || NODE_BASE_FIELDS[i] === "proto_node" || NODE_BASE_FIELDS[i] === "localhost_node" || NODE_BASE_FIELDS[i] === "localport_node") {
					valid = false;
					break;
				}
				obj[NODE_BASE_FIELDS[i]] = "";
			} else {
				obj[NODE_BASE_FIELDS[i]] = db_frpc[k];
			}
		}
		if (!valid) continue;
		var enKey = "frpc_enable_node_" + id;
		obj["enable_node"] = (db_frpc[enKey] === "false") ? "false" : "true";

		var numId = parseInt(id, 10);
		if (numId > node_max) node_max = numId;
		list.push(obj);
	}

	list.sort(function(a, b) {
		return parseInt(a.node, 10) - parseInt(b.node, 10);
	});
	return list;
}

function render_rules_table() {
	var list = getAllConfigs();
	var tbody = E("frpc_rules_tbody");
	var countEl = E("frpc_rules_count");
	if (countEl) {
		countEl.textContent = list.length + " 条规则";
	}
	if (!tbody) return;

	if (list.length === 0) {
		tbody.innerHTML = '<tr class="frpc-empty-row"><td colspan="8">暂无穿透规则，请在上方填写或点击快捷预设添加。</td></tr>';
		return;
	}

	var html = "";
	for (var i = 0; i < list.length; i++) {
		var c = list[i];
		var proto = c.proto_node || "tcp";
		var isVisitor = (proto === "stcp" || proto === "xtcp" || proto === "sudp");
		var isEnabled = (c.enable_node !== "false");

		var nameHtml = isVisitor
			? '<a class="frpc-rule-link" href="javascript:void(0);" onclick="openVisitorModal();" title="点击查看 Visitor 访问端配置参考">' + escHtml(c.subname_node) + '</a>'
			: escHtml(c.subname_node);

		var domainText = c.subdomain_node;
		if ((proto === "tcp" || proto === "udp") && (!domainText || domainText === "none")) {
			domainText = "—";
		} else if (!domainText) {
			domainText = "—";
		}

		var remoteText = c.remoteport_node;
		if (isVisitor && (!remoteText || remoteText === "none")) {
			remoteText = "—";
		} else if (!remoteText) {
			remoteText = "—";
		}

		var flags = [];
		if (c.encryption_node === "true") flags.push("加密");
		if (c.gzip_node === "true") flags.push("压缩");
		var flagText = flags.length ? flags.join(" / ") : "关闭";

		html += '<tr class="' + (isEnabled ? '' : 'is-disabled') + '">';
		html += '<td class="frpc-nowrap"><label class="frpc-switch frpc-switch-sm" title="启用/暂停该条穿透规则（需提交后生效）"><input type="checkbox" ' + (isEnabled ? 'checked="checked"' : '') + ' onchange="toggleRuleEnable(\'' + escHtml(c.node) + '\', this.checked)" /><span class="frpc-slider"></span></label></td>';
		html += '<td class="frpc-nowrap"><span class="frpc-proto-pill">' + escHtml(proto) + '</span></td>';
		html += '<td class="frpc-nowrap">' + nameHtml + '</td>';
		html += '<td>' + escHtml(domainText) + '</td>';
		html += '<td class="frpc-nowrap">' + escHtml(c.localhost_node + ':' + c.localport_node) + '</td>';
		html += '<td class="frpc-nowrap">' + escHtml(remoteText) + '</td>';
		html += '<td class="frpc-nowrap">' + escHtml(flagText) + '</td>';
		html += '<td class="frpc-nowrap">'
			+ '<button type="button" class="frpc-btn frpc-btn-sm" onclick="editRule(\'' + escHtml(c.node) + '\')">编辑</button> '
			+ '<button type="button" class="frpc-btn frpc-btn-sm frpc-btn-danger" onclick="delRule(\'' + escHtml(c.node) + '\')">删除</button>'
			+ '</td>';
		html += '</tr>';
	}
	tbody.innerHTML = html;
}

function proto_onchange(preserveValues) {
	var proto = E("proto_node").value;
	var subDom = E("subdomain_node");
	var remPort = E("remoteport_node");
	var domLabel = E("frpc_dom_label");
	var vhostHttp = E("frpc_common_vhost_http_port").value;
	var vhostHttps = E("frpc_common_vhost_https_port").value;

	if (proto === "http" || proto === "https") {
		remPort.disabled = true;
		subDom.disabled = false;
		domLabel.textContent = "域名（逗号分隔多个）";
		subDom.placeholder = "例如 home.example.com";
		if (!preserveValues) {
			if (subDom.value === "none") subDom.value = "";
			remPort.value = (proto === "http") ? (vhostHttp || "") : (vhostHttps || "");
		}
	} else if (proto === "stcp" || proto === "xtcp" || proto === "sudp") {
		remPort.disabled = true;
		subDom.disabled = false;
		domLabel.textContent = "访问密钥 (secretKey)";
		subDom.placeholder = "必填，访问端需一致";
		if (!preserveValues) {
			if (subDom.value === "none") subDom.value = "";
			remPort.value = "none";
		}
	} else {
		remPort.disabled = false;
		subDom.disabled = true;
		domLabel.textContent = "域名 / 密钥";
		subDom.placeholder = "tcp/udp 无需填写";
		if (!preserveValues) {
			subDom.value = "none";
			if (remPort.value === "none") remPort.value = "";
		}
	}
}

function applyPreset(kind) {
	cancelEditRule(true);
	var vhostHttp = E("frpc_common_vhost_http_port").value;
	var vhostHttps = E("frpc_common_vhost_https_port").value;
	if (kind === "router-http") {
		E("proto_node").value = "http";
		proto_onchange();
		E("subname_node").value = ROUTER_NAME + "-http";
		E("localhost_node").value = "127.0.0.1";
		E("localport_node").value = "80";
		E("remoteport_node").value = vhostHttp || "";
		E("subdomain_node").focus();
	} else if (kind === "router-https") {
		E("proto_node").value = "https";
		proto_onchange();
		E("subname_node").value = ROUTER_NAME + "-https";
		E("localhost_node").value = "127.0.0.1";
		E("localport_node").value = ROUTER_HTTPS_PORT;
		E("remoteport_node").value = vhostHttps || "";
		E("subdomain_node").focus();
	} else if (kind === "router-ssh") {
		E("proto_node").value = "tcp";
		proto_onchange();
		E("subname_node").value = ROUTER_NAME + "-ssh";
		E("localhost_node").value = ROUTER_LAN_IP;
		E("localport_node").value = ROUTER_SSH_PORT;
		E("remoteport_node").value = "";
		E("remoteport_node").focus();
	} else if (kind === "router-ssh-stcp") {
		E("proto_node").value = "stcp";
		proto_onchange();
		E("subname_node").value = ROUTER_NAME + "-ssh-stcp";
		E("localhost_node").value = ROUTER_LAN_IP;
		E("localport_node").value = ROUTER_SSH_PORT;
		E("subdomain_node").focus();
	}
	showToast("已填充路由器预设，补全域名/端口/密钥后点击「添加规则」");
}

function resetRuleForm() {
	E("proto_node").value = "tcp";
	E("subname_node").value = "";
	E("subdomain_node").value = "none";
	E("localhost_node").value = "";
	E("localport_node").value = "";
	E("remoteport_node").value = "";
	E("enable_node").checked = true;
	E("encryption_node").checked = true;
	E("gzip_node").checked = true;
	proto_onchange();
}

function cancelEditRule(silent) {
	editing_node_id = null;
	E("frpc_rule_editor").classList.remove("editing");
	E("frpc_editor_mode_badge").classList.add("frpc-hidden");
	E("frpc_rule_save_btn").textContent = "+ 添加规则";
	E("frpc_rule_cancel_btn").classList.add("frpc-hidden");
	resetRuleForm();
	if (!silent) showToast("已取消编辑");
}

function editRule(id) {
	var list = getAllConfigs();
	var found = null;
	for (var i = 0; i < list.length; i++) {
		if (list[i].node === String(id)) {
			found = list[i];
			break;
		}
	}
	if (!found) return;

	editing_node_id = String(id);
	E("proto_node").value = found.proto_node || "tcp";
	proto_onchange(true);
	E("subname_node").value = found.subname_node || "";
	E("subdomain_node").value = found.subdomain_node || "";
	E("localhost_node").value = found.localhost_node || "";
	E("localport_node").value = found.localport_node || "";
	E("remoteport_node").value = found.remoteport_node || "";
	E("enable_node").checked = (found.enable_node !== "false");
	E("encryption_node").checked = (found.encryption_node === "true");
	E("gzip_node").checked = (found.gzip_node === "true");

	E("frpc_rule_editor").classList.add("editing");
	E("frpc_editor_mode_badge").textContent = "正在编辑规则 #" + id;
	E("frpc_editor_mode_badge").classList.remove("frpc-hidden");
	E("frpc_rule_save_btn").textContent = "保存修改";
	E("frpc_rule_cancel_btn").classList.remove("frpc-hidden");
	E("subname_node").focus();
}

function saveRule() {
	var proto = trim(E("proto_node").value);
	var subname = trim(E("subname_node").value);
	var subdomain = trim(E("subdomain_node").value);
	var localIp = trim(E("localhost_node").value);
	var localPort = trim(E("localport_node").value);
	var remotePort = trim(E("remoteport_node").value);

	if (!subname || !localIp || !localPort) {
		alert("名称、内网 IP 和内网端口不能为空！");
		return;
	}
	if (!/^\d+$/.test(localPort) || parseInt(localPort, 10) < 1 || parseInt(localPort, 10) > 65535) {
		alert("内网端口必须是 1~65535 的数字！");
		return;
	}

	if (proto === "tcp" || proto === "udp") {
		if (!remotePort || !/^\d+$/.test(remotePort) || parseInt(remotePort, 10) < 1 || parseInt(remotePort, 10) > 65535) {
			alert("tcp / udp 规则必须填写有效的远程端口（1~65535）！");
			return;
		}
		subdomain = "none";
	} else if (proto === "stcp" || proto === "xtcp" || proto === "sudp") {
		if (!subdomain || subdomain === "none") {
			alert(proto + " 规则必须填写访问密钥 (secretKey)！");
			return;
		}
		remotePort = "none";
	} else if (proto === "http" || proto === "https") {
		if (!subdomain || subdomain === "none") {
			alert("http / https 规则必须填写域名！");
			return;
		}
		if (!remotePort) {
			remotePort = (proto === "http") ? (trim(E("frpc_common_vhost_http_port").value) || "80") : (trim(E("frpc_common_vhost_https_port").value) || "443");
		}
	}

	// Duplicate proxy name check (required by frpc >= 0.70.0)
	var existing = getAllConfigs();
	for (var i = 0; i < existing.length; i++) {
		if (existing[i].subname_node === subname && existing[i].node !== editing_node_id) {
			alert("已存在同名规则「" + subname + "」，frpc v0.70+ 不允许重复的代理名称，请修改名称！");
			return;
		}
	}

	var targetId = editing_node_id ? editing_node_id : String(node_max + 1);
	var ns = {};
	ns["frpc_proto_node_" + targetId] = proto;
	ns["frpc_subname_node_" + targetId] = subname;
	ns["frpc_subdomain_node_" + targetId] = subdomain;
	ns["frpc_localhost_node_" + targetId] = localIp;
	ns["frpc_localport_node_" + targetId] = localPort;
	ns["frpc_remoteport_node_" + targetId] = remotePort;
	ns["frpc_encryption_node_" + targetId] = E("encryption_node").checked ? "true" : "false";
	ns["frpc_gzip_node_" + targetId] = E("gzip_node").checked ? "true" : "false";
	ns["frpc_enable_node_" + targetId] = E("enable_node").checked ? "true" : "false";

	var postData = {
		"id": parseInt(Math.random() * 100000000, 10),
		"method": "dummy_script.sh",
		"params": [],
		"fields": ns
	};
	$.ajax({
		type: "POST",
		cache: false,
		url: "/_api/",
		data: JSON.stringify(postData),
		dataType: "json",
		success: function() {
			var wasEditing = !!editing_node_id;
			get_dbus_data(false);
			cancelEditRule(true);
			showToast(wasEditing ? "规则已更新，请点击「保存并应用」生效" : "规则已添加，请点击「保存并应用」生效");
		},
		error: function() {
			alert("保存规则失败，请重试！");
		}
	});
}

function toggleRuleEnable(id, checked) {
	var ns = {};
	ns["frpc_enable_node_" + id] = checked ? "true" : "false";
	var postData = {
		"id": parseInt(Math.random() * 100000000, 10),
		"method": "dummy_script.sh",
		"params": [],
		"fields": ns
	};
	$.ajax({
		type: "POST",
		cache: false,
		url: "/_api/",
		data: JSON.stringify(postData),
		dataType: "json",
		success: function() {
			db_frpc["frpc_enable_node_" + id] = checked ? "true" : "false";
			render_rules_table();
			showToast("规则 #" + id + " 已" + (checked ? "启用" : "暂停") + "，请点击「保存并应用」生效");
		}
	});
}

function delRule(id) {
	if (!confirm("确定要删除规则 #" + id + " 吗？")) return;
	var ns = {};
	for (var i = 0; i < NODE_BASE_FIELDS.length; i++) {
		ns["frpc_" + NODE_BASE_FIELDS[i] + "_" + id] = "";
	}
	ns["frpc_enable_node_" + id] = "";

	var postData = {
		"id": parseInt(Math.random() * 100000000, 10),
		"method": "dummy_script.sh",
		"params": [],
		"fields": ns
	};
	$.ajax({
		type: "POST",
		cache: false,
		url: "/_api/",
		data: JSON.stringify(postData),
		dataType: "json",
		success: function() {
			if (editing_node_id === String(id)) {
				cancelEditRule(true);
			}
			get_dbus_data(false);
			showToast("规则已删除，请点击「保存并应用」生效");
		}
	});
}

/* ==================== Custom Config Helpers ==================== */
function insertTomlTemplate() {
	var el = E("frpc_config");
	if (el.value.trim() && !confirm("当前编辑器已有内容，确定用 TOML 示例覆盖吗？")) {
		return;
	}
	el.value = [
		'# frpc v0.72+ TOML 配置示例',
		'serverAddr = "your.frps.server"',
		'serverPort = 7000',
		'user = "' + ROUTER_NAME + '"',
		'# clientID = "asus-home-router"',
		'',
		'auth.method = "token"',
		'auth.token = "your-secret-token"',
		'',
		'transport.protocol = "tcp"',
		'transport.tcpMux = true',
		'# transport.wireProtocol = "v2"  # 需要 frps >= v0.69.0',
		'transport.tls.enable = true',
		'',
		'log.to = "/tmp/frpc.log"',
		'log.level = "info"',
		'log.maxDays = 3',
		'',
		'[[proxies]]',
		'name = "router-ssh"',
		'type = "tcp"',
		'enabled = true',
		'localIP = "' + ROUTER_LAN_IP + '"',
		'localPort = ' + ROUTER_SSH_PORT,
		'remotePort = 6022'
	].join("\n");
	update_custom_format_badge();
	autosize_frpc_config();
	showToast("已填入 TOML 配置示例");
}

function importActiveConfToCustom() {
	fetchActiveConfigText(function(text, confName) {
		if (!text) {
			alert("当前尚未生成生效的配置文件，请先在简单设置中保存一次。");
			return;
		}
		var el = E("frpc_config");
		if (el.value.trim() && !confirm("确定用当前生效配置（" + confName + "）覆盖编辑器内容吗？")) {
			return;
		}
		el.value = text;
		update_custom_format_badge();
		autosize_frpc_config();
		showToast("已导入 " + confName);
	});
}

function clearCustomEditor() {
	var el = E("frpc_config");
	if (!el.value.trim()) return;
	if (!confirm("确定清空自定义配置编辑器内容吗？")) return;
	el.value = "";
	update_custom_format_badge();
	autosize_frpc_config();
}

/* ==================== Submit & Verify ==================== */
function buildSubmitFields() {
	var fields = {};
	for (var i = 0; i < PARAMS_INPUT.length; i++) {
		var key = PARAMS_INPUT[i];
		var el = E(key);
		fields[key] = el ? trim(el.value) : "";
	}
	for (var j = 0; j < PARAMS_CHECK.length; j++) {
		var ckey = PARAMS_CHECK[j];
		var cel = E(ckey);
		fields[ckey] = (cel && cel.checked) ? "1" : "0";
	}
	for (var k = 0; k < PARAMS_BASE64.length; k++) {
		var bkey = PARAMS_BASE64[k];
		var bel = E(bkey);
		var raw = bel ? bel.value : "";
		fields[bkey] = raw.trim() ? Base64.encode(raw) : "";
	}
	return fields;
}

function frpc_submit(actionCode) {
	var isVerifyOnly = (actionCode === 4);
	var isEnable = E("frpc_enable").checked;
	var isCustom = E("frpc_customize_conf").checked;

	if (isVerifyOnly || isEnable) {
		if (isCustom) {
			if (!trim(E("frpc_config").value)) {
				alert("自定义配置内容不能为空！");
				switch_tab("custom");
				E("frpc_config").focus();
				return;
			}
		} else {
			var addr = trim(E("frpc_common_server_addr").value);
			var port = trim(E("frpc_common_server_port").value);
			if (!addr || !port || !/^\d+$/.test(port)) {
				alert("请填写有效的服务器地址和数字端口！");
				switch_tab("simple");
				return;
			}
			var pool = trim(E("frpc_common_pool_count").value);
			if (pool && (!/^\d+$/.test(pool) || parseInt(pool, 10) > 200)) {
				alert("连接池数量请填写 0~200 之间的数字，或留空！");
				return;
			}
		}
	}

	var cronVal = trim(E("frpc_common_cron_time").value);
	if (cronVal && !/^\d+$/.test(cronVal)) {
		alert("定时注册间隔请填写数字（0 表示关闭）！");
		return;
	}

	var fields = buildSubmitFields();
	var uid = parseInt(Math.random() * 100000000, 10);
	var postData = {
		"id": uid,
		"method": "frpc_config.sh",
		"params": [actionCode],
		"fields": fields
	};

	openSubmitModal(isVerifyOnly ? "Frpc 配置校验日志" : "Frpc 应用配置日志", true);

	$.ajax({
		url: "/_api/",
		cache: false,
		type: "POST",
		dataType: "json",
		data: JSON.stringify(postData),
		success: function(response) {
			if (response && response.result == uid) {
				pollSubmitLog(isVerifyOnly);
			} else {
				setSubmitModalDone(false, "服务端返回异常，请重试。");
			}
		},
		error: function() {
			setSubmitModalDone(false, "提交请求失败，请检查路由器连接后重试。");
		}
	});
}

function cleanSubmitLog(s) {
	if (!s) return "";
	return s
		.replace(/\r/g, "")
		.replace(/^.*FRPC_RESULT=.*$/gm, "")
		.replace(/^.*XU6J03M16.*$/gm, "")
		.replace(/\n{3,}/g, "\n\n")
		.trim() + "\n";
}

function openSubmitModal(title, isRunning) {
	stopSubmitTimers();
	E("frpc_submit_modal_title").textContent = title;
	var badge = E("frpc_submit_status_badge");
	badge.className = "frpc-badge " + (isRunning ? "frpc-badge-warn" : "frpc-badge-neutral");
	badge.textContent = isRunning ? "执行中..." : "历史记录";
	E("frpc_submit_log_area").value = isRunning ? "正在等待脚本输出...\n" : "";
	E("frpc_submit_close_btn").textContent = "关闭";
	E("frpc_submit_modal").classList.remove("frpc-hidden");
}

function stopSubmitTimers() {
	if (submit_poll_timer) {
		clearTimeout(submit_poll_timer);
		submit_poll_timer = null;
	}
	if (submit_countdown_timer) {
		clearTimeout(submit_countdown_timer);
		submit_countdown_timer = null;
	}
	submit_countdown = -1;
	submit_poll_tries = 0;
}

function closeSubmitModal() {
	stopSubmitTimers();
	E("frpc_submit_modal").classList.add("frpc-hidden");
	get_dbus_data(false);
	get_status();
}

function setSubmitModalDone(ok, extraMsg) {
	var badge = E("frpc_submit_status_badge");
	badge.className = "frpc-badge " + (ok ? "frpc-badge-ok" : "frpc-badge-err");
	badge.textContent = ok ? "已完成" : "失败";
	if (extraMsg) {
		E("frpc_submit_log_area").value = extraMsg;
	}
	get_dbus_data(false);
	get_status();
}

function startCloseCountdown(sec) {
	submit_countdown = sec;
	function tick() {
		if (submit_countdown <= 0) {
			closeSubmitModal();
			return;
		}
		E("frpc_submit_close_btn").textContent = "关闭 (" + submit_countdown + "s)";
		submit_countdown--;
		submit_countdown_timer = setTimeout(tick, 1000);
	}
	tick();
}

function pollSubmitLog(isVerifyOnly) {
	$.ajax({
		url: "/_temp/frpc_submit_log.txt",
		type: "GET",
		cache: false,
		dataType: "text",
		success: function(res) {
			var ta = E("frpc_submit_log_area");
			var wasBottom = (ta.scrollHeight - ta.scrollTop - ta.clientHeight) < 40;
			var done = (res.indexOf("XU6J03M16") !== -1);
			var ok = (res.indexOf("FRPC_RESULT=OK") !== -1);
			ta.value = cleanSubmitLog(res);
			if (wasBottom) ta.scrollTop = ta.scrollHeight;

			if (done) {
				setSubmitModalDone(ok);
				if (ok && !isVerifyOnly) {
					startCloseCountdown(5);
				}
				return;
			}
			submit_poll_timer = setTimeout(function() { pollSubmitLog(isVerifyOnly); }, 500);
		},
		error: function() {
			submit_poll_tries++;
			if (submit_poll_tries <= 24) {
				submit_poll_timer = setTimeout(function() { pollSubmitLog(isVerifyOnly); }, 500);
				return;
			}
			setSubmitModalDone(false, "未能读取提交日志文件，请稍后重试。");
		}
	});
}

function openSubmitLogModal() {
	openSubmitModal("上次提交 / 校验日志", false);
	$.ajax({
		url: "/_temp/frpc_submit_log.txt",
		type: "GET",
		cache: false,
		dataType: "text",
		success: function(res) {
			var ta = E("frpc_submit_log_area");
			ta.value = cleanSubmitLog(res);
			ta.scrollTop = ta.scrollHeight;
		},
		error: function() {
			E("frpc_submit_log_area").value = "暂无提交日志，请先点击「保存并应用」或「仅校验配置」。";
		}
	});
}

/* ==================== Viewer Modal (Config / Visitor / Run Log) ==================== */
function fetchActiveConfigText(cb) {
	var candidates = [];
	if (frpc_status_data && frpc_status_data.conf_name) {
		candidates.push(frpc_status_data.conf_name);
	}
	var fallbacks = [".frpc.toml", ".frpc.ini", ".frpc.yaml", ".frpc.json"];
	for (var i = 0; i < fallbacks.length; i++) {
		if (candidates.indexOf(fallbacks[i]) === -1) candidates.push(fallbacks[i]);
	}

	var idx = 0;
	function tryNext() {
		if (idx >= candidates.length) {
			cb("", "");
			return;
		}
		var name = candidates[idx++];
		$.ajax({
			url: "/_temp/" + name,
			type: "GET",
			cache: false,
			dataType: "text",
			success: function(res) {
				if (res && res.trim()) {
					cb(res, name);
				} else {
					tryNext();
				}
			},
			error: function() {
				tryNext();
			}
		});
	}
	tryNext();
}

function openConfModal() {
	current_viewer_mode = "conf";
	E("frpc_viewer_title").textContent = "当前生效配置";
	E("frpc_viewer_note").textContent = "正在读取当前生效配置文件...";
	E("frpc_viewer_area").value = "";
	E("frpc_viewer_refresh_btn").classList.add("frpc-hidden");
	E("frpc_viewer_clear_btn").classList.add("frpc-hidden");
	E("frpc_viewer_modal").classList.remove("frpc-hidden");

	fetchActiveConfigText(function(text, confName) {
		if (text) {
			current_viewer_filename = confName.replace(/^\./, "");
			E("frpc_viewer_note").textContent = "文件路径：/tmp/upload/" + confName + "（只读预览，可复制或下载到本地）";
			E("frpc_viewer_area").value = text;
		} else {
			current_viewer_filename = "frpc.toml";
			E("frpc_viewer_note").textContent = "尚未检测到生效的配置文件";
			E("frpc_viewer_area").value = "当前暂无已生成的配置文件，请先开启或校验配置。";
		}
	});
}

function openVisitorModal() {
	current_viewer_mode = "visitor";
	E("frpc_viewer_title").textContent = "STCP / XTCP / SUDP 访问端 (Visitor) 配置参考";
	E("frpc_viewer_note").textContent = "正在读取访问端参考配置...";
	E("frpc_viewer_area").value = "";
	E("frpc_viewer_refresh_btn").classList.add("frpc-hidden");
	E("frpc_viewer_clear_btn").classList.add("frpc-hidden");
	E("frpc_viewer_modal").classList.remove("frpc-hidden");

	var candidates = [];
	if (frpc_status_data && frpc_status_data.visitor_name) {
		candidates.push(frpc_status_data.visitor_name);
	}
	if (candidates.indexOf(".frpc_stcp.toml") === -1) candidates.push(".frpc_stcp.toml");
	if (candidates.indexOf(".frpc_stcp.ini") === -1) candidates.push(".frpc_stcp.ini");

	var idx = 0;
	function tryNext() {
		if (idx >= candidates.length) {
			E("frpc_viewer_note").textContent = "未找到访问端参考配置";
			E("frpc_viewer_area").value = "当前未生成 stcp / xtcp / sudp 访问端配置，请先添加对应规则并保存应用。";
			return;
		}
		var name = candidates[idx++];
		$.ajax({
			url: "/_temp/" + name,
			type: "GET",
			cache: false,
			dataType: "text",
			success: function(res) {
				if (res && res.trim()) {
					current_viewer_filename = "frpc_visitor.toml";
					E("frpc_viewer_note").textContent = "文件路径：/tmp/upload/" + name + "（复制到远端访问机器的 frpc 配置中即可使用）";
					E("frpc_viewer_area").value = res;
				} else {
					tryNext();
				}
			},
			error: tryNext
		});
	}
	tryNext();
}

function openRunLogModal() {
	current_viewer_mode = "runlog";
	current_viewer_filename = "frpc_run_log.txt";
	E("frpc_viewer_title").textContent = "Frpc 运行日志（最近 250 行）";
	E("frpc_viewer_note").textContent = "日志来源：/tmp/frpc.log（需在简单设置开启日志记录，或在自定义配置中配置 log.to）";
	E("frpc_viewer_area").value = "正在加载运行日志...";
	E("frpc_viewer_refresh_btn").classList.remove("frpc-hidden");
	E("frpc_viewer_clear_btn").classList.remove("frpc-hidden");
	E("frpc_viewer_modal").classList.remove("frpc-hidden");
	refreshRunLog();
}

function refreshRunLog() {
	var postData = {
		"id": parseInt(Math.random() * 100000000, 10),
		"method": "frpc_config.sh",
		"params": [2],
		"fields": ""
	};
	$.ajax({
		url: "/_api/",
		type: "POST",
		cache: false,
		dataType: "json",
		data: JSON.stringify(postData),
		success: function() {
			$.ajax({
				url: "/_temp/frpc_run_log.txt",
				type: "GET",
				cache: false,
				dataType: "text",
				success: function(res) {
					var ta = E("frpc_viewer_area");
					ta.value = res || "日志为空。";
					ta.scrollTop = ta.scrollHeight;
				},
				error: function() {
					E("frpc_viewer_area").value = "读取运行日志失败。";
				}
			});
		},
		error: function() {
			E("frpc_viewer_area").value = "请求运行日志失败。";
		}
	});
}

function clearRunLog() {
	if (!confirm("确定清空 frpc 运行日志吗？")) return;
	var postData = {
		"id": parseInt(Math.random() * 100000000, 10),
		"method": "frpc_config.sh",
		"params": [3],
		"fields": ""
	};
	$.ajax({
		url: "/_api/",
		type: "POST",
		cache: false,
		dataType: "json",
		data: JSON.stringify(postData),
		success: function() {
			E("frpc_viewer_area").value = "运行日志已清空。\n";
			showToast("运行日志已清空");
		}
	});
}

function closeViewerModal() {
	E("frpc_viewer_modal").classList.add("frpc-hidden");
}

function copyTextarea(id) {
	try {
		var ta = E(id);
		if (!ta) return;
		if (navigator.clipboard && navigator.clipboard.writeText) {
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
		a.download = filename || "frpc.txt";
		document.body.appendChild(a);
		a.click();
		document.body.removeChild(a);
		setTimeout(function() { try { URL.revokeObjectURL(url); } catch (e) {} }, 1000);
	} catch (e) {}
}
</script>
</head>
<body id="app" skin='<% nvram_get("sc_skin"); %>' onload="initial();">
<div id="TopBanner"></div>
<div id="Loading" class="popup_bg"></div>
<iframe name="hidden_frame" id="hidden_frame" src="" width="0" height="0" frameborder="0"></iframe>
<form method="POST" name="form" action="/applydb.cgi?p=frpc" target="hidden_frame">
<input type="hidden" name="current_page" value="Module_frpc.asp"/>
<input type="hidden" name="next_page" value="Module_frpc.asp"/>
<input type="hidden" name="group_id" value=""/>
<input type="hidden" name="modified" value="0"/>
<input type="hidden" name="action_mode" value=""/>
<input type="hidden" name="action_script" value=""/>
<input type="hidden" name="action_wait" value="5"/>
<input type="hidden" name="first_time" value=""/>
<input type="hidden" name="preferred_lang" id="preferred_lang" value='<% nvram_get("preferred_lang"); %>'/>
<input type="hidden" name="firmver" value='<% nvram_get("firmver"); %>'/>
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
									<div class="frpc-wrap">
										<!-- Header -->
										<div class="frpc-header">
											<div class="frpc-title-group">
												<span class="frpc-title">Frpc 内网穿透</span>
												<span id="frpc_plugin_ver_badge" class="frpc-badge">插件 v3.2</span>
												<span id="frpc_bin_ver_badge" class="frpc-badge frpc-badge-neutral">核心 0.72.1</span>
												<a class="frpc-badge frpc-badge-link" href="https://raw.githubusercontent.com/koolshare/rogsoft/master/frpc/Changelog.txt" target="_blank" rel="noopener noreferrer">更新日志 ↗</a>
											</div>
											<div class="frpc-header-actions">
												<button type="button" class="frpc-btn frpc-btn-back" onclick="reload_Soft_Center();">返回软件中心</button>
											</div>
										</div>

										<!-- Sponsor Notice -->
										<div class="frpc-notice">
											<div>
												广告：不会搭建 frp 服务器？搞不定域名？试试国内 frp 隧道服务：
												<a href="https://dashboard.passnat.com/reg?aff=mhGZMu" target="_blank">PassNAT</a>，月付低至 6 元享 BGP 高速节点
											</div>
										</div>

										<!-- Status & Master Switch Hero Card -->
										<div class="frpc-card frpc-card-hero">
											<div class="frpc-status-top">
												<div class="frpc-status-main">
													<span id="frpc_status_dot" class="frpc-dot"></span>
													<div class="frpc-status-text-wrap">
														<div id="frpc_status_text" class="frpc-status-line">正在获取运行状态...</div>
														<div id="frpc_status_meta" class="frpc-status-meta"></div>
													</div>
												</div>
												<label class="frpc-master-switch" for="frpc_enable">
													<span class="frpc-master-switch-label">启用 Frpc</span>
													<span class="frpc-switch">
														<input id="frpc_enable" name="frpc_enable" type="checkbox" />
														<span class="frpc-slider"></span>
													</span>
												</label>
											</div>
											<div class="frpc-status-bottom">
												<div class="frpc-cron-inline">
													<span>定时重连：每</span>
													<input type="text" id="frpc_common_cron_time" name="frpc_common_cron_time" class="frpc-input frpc-input-xs" maxlength="3" value="30" />
													<select id="frpc_common_cron_hour_min" name="frpc_common_cron_hour_min" class="frpc-select frpc-select-xs">
														<option value="min">分钟</option>
														<option value="hour">小时</option>
													</select>
													<span>（0 为关闭）</span>
												</div>
												<div class="frpc-quick-actions">
													<button type="button" class="frpc-btn frpc-btn-sm" onclick="openConfModal();">查看当前配置</button>
													<button type="button" id="frpc_visitor_btn" class="frpc-btn frpc-btn-sm frpc-hidden" onclick="openVisitorModal();">Visitor 参考</button>
													<button type="button" class="frpc-btn frpc-btn-sm" onclick="openRunLogModal();">运行日志</button>
													<button type="button" class="frpc-btn frpc-btn-sm" onclick="openSubmitLogModal();">提交日志</button>
												</div>
											</div>
										</div>

										<!-- Mode Tabs -->
										<div class="frpc-tabs">
											<button type="button" id="tab_simple" class="frpc-tab-btn is-active" onclick="switch_tab('simple');">
												<span>简单设置（表单生成 TOML）</span>
												<span id="tab_simple_tag" class="frpc-badge frpc-badge-ok">当前生效</span>
											</button>
											<button type="button" id="tab_custom" class="frpc-tab-btn" onclick="switch_tab('custom');">
												<span>自定义设置（TOML / INI / YAML / JSON）</span>
												<span id="tab_custom_tag" class="frpc-badge frpc-badge-ok frpc-hidden">当前生效</span>
											</button>
										</div>

										<!-- Panel: Simple Mode -->
										<div id="panel_simple">
											<div id="simple_override_banner" class="frpc-mode-banner frpc-hidden">
												<span>当前已启用「自定义配置」，此处简单设置仅作保留，提交时不会生效。</span>
												<button type="button" class="frpc-btn frpc-btn-sm" onclick="disableCustomModeNow();">切回简单设置</button>
											</div>

											<!-- Card: Server Connection -->
											<div class="frpc-card">
												<div class="frpc-card-head">
													<div class="frpc-card-title">服务端连接配置</div>
													<span class="frpc-card-sub">自动生成标准 TOML 配置</span>
												</div>
												<div class="frpc-grid">
													<div class="frpc-field">
														<label class="frpc-label" for="frpc_common_server_addr">服务器地址 <span class="frpc-hint">IP 或域名</span></label>
														<input type="text" id="frpc_common_server_addr" name="frpc_common_server_addr" class="frpc-input" maxlength="128" placeholder="例如 1.2.3.4 或 frp.example.com" />
													</div>
													<div class="frpc-field">
														<label class="frpc-label" for="frpc_common_server_port">服务器端口 <span class="frpc-hint">bindPort</span></label>
														<input type="text" id="frpc_common_server_port" name="frpc_common_server_port" class="frpc-input" maxlength="6" placeholder="例如 7000" />
													</div>
													<div class="frpc-field">
														<label class="frpc-label" for="frpc_common_privilege_token">Token 鉴权密钥 <span class="frpc-hint">可留空</span></label>
														<div class="frpc-input-group">
															<input type="password" id="frpc_common_privilege_token" name="frpc_common_privilege_token" class="frpc-input" autocomplete="new-password" autocorrect="off" autocapitalize="off" maxlength="256" placeholder="与服务端 auth.token 一致" />
															<button type="button" id="frpc_token_toggle_btn" class="frpc-btn frpc-btn-sm" onclick="toggleTokenVisibility();">显示</button>
														</div>
													</div>
													<div class="frpc-field">
														<label class="frpc-label" for="frpc_common_user">Frpc 用户名 <span class="frpc-hint">留空自动用路由器型号</span></label>
														<input type="text" id="frpc_common_user" name="frpc_common_user" class="frpc-input" maxlength="50" placeholder="例如 RT-BE88U" />
													</div>
													<div class="frpc-field">
														<label class="frpc-label" for="frpc_common_protocol">底层通信协议 <span class="frpc-hint">transport.protocol</span></label>
														<select id="frpc_common_protocol" name="frpc_common_protocol" class="frpc-select">
															<option value="tcp">tcp（默认）</option>
															<option value="kcp">kcp</option>
															<option value="quic">quic</option>
															<option value="websocket">websocket</option>
															<option value="wss">wss</option>
														</select>
													</div>
													<div class="frpc-field">
														<label class="frpc-label" for="frpc_common_tcp_mux">TCP 多路复用 <span class="frpc-hint">transport.tcpMux</span></label>
														<select id="frpc_common_tcp_mux" name="frpc_common_tcp_mux" class="frpc-select">
															<option value="true">开启（推荐）</option>
															<option value="false">关闭</option>
														</select>
													</div>
													<div class="frpc-field">
														<label class="frpc-label" for="frpc_common_vhost_http_port">HTTP vhost 端口 <span class="frpc-hint">可选，用于自动填充</span></label>
														<input type="text" id="frpc_common_vhost_http_port" name="frpc_common_vhost_http_port" class="frpc-input" maxlength="6" placeholder="可留空，例如 80" />
													</div>
													<div class="frpc-field">
														<label class="frpc-label" for="frpc_common_vhost_https_port">HTTPS vhost 端口 <span class="frpc-hint">可选，用于自动填充</span></label>
														<input type="text" id="frpc_common_vhost_https_port" name="frpc_common_vhost_https_port" class="frpc-input" maxlength="6" placeholder="可留空，例如 443" />
													</div>
												</div>
											</div>

											<!-- Card: Advanced Transport & Logging -->
											<div class="frpc-card">
												<div class="frpc-card-head">
													<div class="frpc-card-title">
														<span>高级传输与日志</span>
														<span class="frpc-badge">v0.67–0.72 新特性</span>
													</div>
													<span class="frpc-card-sub">均可选，留空保持默认兼容行为</span>
												</div>
												<div class="frpc-grid">
													<div class="frpc-field">
														<label class="frpc-label" for="frpc_common_wire_protocol">控制流协议 <span class="frpc-hint">wireProtocol</span></label>
														<select id="frpc_common_wire_protocol" name="frpc_common_wire_protocol" class="frpc-select">
															<option value="">默认（自动兼容所有 frps）</option>
															<option value="v1">v1（传统协议）</option>
															<option value="v2">v2（AEAD 加密，需 frps ≥ v0.69）</option>
														</select>
													</div>
													<div class="frpc-field">
														<label class="frpc-label" for="frpc_common_tls_enable">TLS 传输加密 <span class="frpc-hint">transport.tls.enable</span></label>
														<select id="frpc_common_tls_enable" name="frpc_common_tls_enable" class="frpc-select">
															<option value="">默认（跟随 frpc 默认值）</option>
															<option value="true">强制开启</option>
															<option value="false">强制关闭</option>
														</select>
													</div>
													<div class="frpc-field">
														<label class="frpc-label" for="frpc_common_client_id">客户端标识 clientID <span class="frpc-hint">frps 面板识别</span></label>
														<input type="text" id="frpc_common_client_id" name="frpc_common_client_id" class="frpc-input" maxlength="64" placeholder="可选，留空由服务端分配" />
													</div>
													<div class="frpc-field">
														<label class="frpc-label" for="frpc_common_pool_count">连接池数量 poolCount <span class="frpc-hint">预先建立连接</span></label>
														<input type="text" id="frpc_common_pool_count" name="frpc_common_pool_count" class="frpc-input" maxlength="4" placeholder="可选，例如 5" />
													</div>
													<div class="frpc-field">
														<label class="frpc-label" for="frpc_common_log_file">运行日志记录 <span class="frpc-hint">/tmp/frpc.log</span></label>
														<select id="frpc_common_log_file" name="frpc_common_log_file" class="frpc-select">
															<option value="/dev/null">关闭</option>
															<option value="/tmp/frpc.log">开启（写入 /tmp/frpc.log）</option>
														</select>
													</div>
													<div id="frpc_log_level_field" class="frpc-field frpc-hidden">
														<label class="frpc-label" for="frpc_common_log_level">日志等级 <span class="frpc-hint">log.level</span></label>
														<select id="frpc_common_log_level" name="frpc_common_log_level" class="frpc-select">
															<option value="info">info</option>
															<option value="warn">warn</option>
															<option value="error">error</option>
															<option value="debug">debug</option>
														</select>
													</div>
													<div id="frpc_log_days_field" class="frpc-field frpc-hidden">
														<label class="frpc-label" for="frpc_common_log_max_days">日志保留天数 <span class="frpc-hint">log.maxDays</span></label>
														<select id="frpc_common_log_max_days" name="frpc_common_log_max_days" class="frpc-select">
															<option value="1">1 天</option>
															<option value="2">2 天</option>
															<option value="3">3 天</option>
															<option value="4">4 天</option>
															<option value="5">5 天</option>
															<option value="6">6 天</option>
															<option value="7">7 天</option>
														</select>
													</div>
												</div>
											</div>

											<!-- Card: Proxy Rules -->
											<div class="frpc-card">
												<div class="frpc-card-head">
													<div class="frpc-card-title">
														<span>穿透服务规则</span>
														<span id="frpc_rules_count" class="frpc-badge frpc-badge-neutral">0 条规则</span>
													</div>
													<div class="frpc-presets">
														<span class="frpc-hint">快捷填充：</span>
														<button type="button" class="frpc-btn frpc-btn-sm" onclick="applyPreset('router-http');">路由器 HTTP</button>
														<button type="button" class="frpc-btn frpc-btn-sm" onclick="applyPreset('router-https');">路由器 HTTPS</button>
														<button type="button" class="frpc-btn frpc-btn-sm" onclick="applyPreset('router-ssh');">SSH</button>
														<button type="button" class="frpc-btn frpc-btn-sm" onclick="applyPreset('router-ssh-stcp');">SSH STCP</button>
													</div>
												</div>

												<div id="frpc_rule_editor" class="frpc-rule-editor">
													<div class="frpc-editor-grid">
														<div class="frpc-field">
															<label class="frpc-label" for="proto_node">协议</label>
															<select id="proto_node" name="proto_node" class="frpc-select" onchange="proto_onchange();">
																<option value="tcp">tcp</option>
																<option value="udp">udp</option>
																<option value="http">http</option>
																<option value="https">https</option>
																<option value="stcp">stcp</option>
																<option value="xtcp">xtcp</option>
																<option value="sudp">sudp</option>
															</select>
														</div>
														<div class="frpc-field">
															<label class="frpc-label" for="subname_node">规则名称</label>
															<input type="text" id="subname_node" name="subname_node" class="frpc-input" maxlength="50" placeholder="唯一名称" />
														</div>
														<div class="frpc-field">
															<label class="frpc-label" for="subdomain_node"><span id="frpc_dom_label">域名 / 密钥</span></label>
															<input type="text" id="subdomain_node" name="subdomain_node" class="frpc-input" maxlength="250" value="none" disabled="disabled" />
														</div>
														<div class="frpc-field">
															<label class="frpc-label" for="localhost_node">内网 IP</label>
															<input type="text" id="localhost_node" name="localhost_node" class="frpc-input" maxlength="64" placeholder="127.0.0.1" />
														</div>
														<div class="frpc-field">
															<label class="frpc-label" for="localport_node">内网端口</label>
															<input type="text" id="localport_node" name="localport_node" class="frpc-input" maxlength="6" placeholder="22" />
														</div>
														<div class="frpc-field">
															<label class="frpc-label" for="remoteport_node">远程端口</label>
															<input type="text" id="remoteport_node" name="remoteport_node" class="frpc-input" maxlength="6" placeholder="6022" />
														</div>
													</div>
													<div class="frpc-editor-bar">
														<div class="frpc-check-group">
															<span id="frpc_editor_mode_badge" class="frpc-badge frpc-badge-warn frpc-hidden">正在编辑</span>
															<label class="frpc-check-label"><input type="checkbox" id="enable_node" checked="checked" /> 启用此规则</label>
															<label class="frpc-check-label"><input type="checkbox" id="encryption_node" name="encryption_node" checked="checked" /> 加密</label>
															<label class="frpc-check-label"><input type="checkbox" id="gzip_node" name="gzip_node" checked="checked" /> 压缩</label>
														</div>
														<div style="display:flex;gap:6px;">
															<button type="button" id="frpc_rule_cancel_btn" class="frpc-btn frpc-btn-sm frpc-hidden" onclick="cancelEditRule();">取消</button>
															<button type="button" id="frpc_rule_save_btn" class="frpc-btn frpc-btn-sm" onclick="saveRule();">+ 添加规则</button>
														</div>
													</div>
												</div>

												<div class="frpc-table-wrap">
													<table class="frpc-table">
														<thead>
															<tr>
																<th width="48">启用</th>
																<th width="56">协议</th>
																<th>名称</th>
																<th>域名 / 密钥</th>
																<th>内网目标</th>
																<th width="64">远程端口</th>
																<th width="72">传输选项</th>
																<th width="96">操作</th>
															</tr>
														</thead>
														<tbody id="frpc_rules_tbody">
															<tr class="frpc-empty-row"><td colspan="8">正在加载规则...</td></tr>
														</tbody>
													</table>
												</div>
											</div>
										</div>

										<!-- Panel: Custom Mode -->
										<div id="panel_custom" class="frpc-hidden">
											<div id="custom_preview_banner" class="frpc-mode-banner frpc-hidden">
												<span>当前尚未勾选「启用自定义配置」，直接提交仍会使用「简单设置」。</span>
												<button type="button" class="frpc-btn frpc-btn-sm" onclick="enableCustomModeNow();">立即启用自定义配置</button>
											</div>

											<div class="frpc-card">
												<div class="frpc-custom-toolbar">
													<div style="display:flex;align-items:center;gap:10px;flex-wrap:wrap;">
														<label class="frpc-master-switch" for="frpc_customize_conf" style="padding:4px 10px;">
															<span class="frpc-master-switch-label" style="font-size:12.5px;">启用自定义配置</span>
															<span class="frpc-switch frpc-switch-sm">
																<input type="checkbox" id="frpc_customize_conf" name="frpc_customize_conf" />
																<span class="frpc-slider"></span>
															</span>
														</label>
														<span id="frpc_custom_fmt_badge" class="frpc-badge">自动识别格式：未填写</span>
													</div>
													<div style="display:flex;align-items:center;gap:6px;flex-wrap:wrap;">
														<button type="button" class="frpc-btn frpc-btn-sm" onclick="insertTomlTemplate();">填入 TOML 示例</button>
														<button type="button" class="frpc-btn frpc-btn-sm" onclick="importActiveConfToCustom();">导入当前配置</button>
														<button type="button" class="frpc-btn frpc-btn-sm frpc-btn-danger" onclick="clearCustomEditor();">清空</button>
													</div>
												</div>

												<textarea id="frpc_config" name="frpc_config" class="frpc-code-editor" autocomplete="off" autocorrect="off" autocapitalize="off" spellcheck="false" placeholder='serverAddr = "127.0.0.1"&#10;serverPort = 7000&#10;&#10;[[proxies]]&#10;name = "ssh"&#10;type = "tcp"&#10;localIP = "127.0.0.1"&#10;localPort = 22&#10;remotePort = 6000'></textarea>

												<div class="frpc-hint" style="margin-top:8px;">
													支持 <b>TOML（推荐）</b>、<b>YAML</b>、<b>JSON</b> 及传统 <b>INI</b> 格式；提交时后端自动识别格式并在重启前运行 <code>frpc verify</code> 校验，校验失败不会中断正在运行的服务。
												</div>
											</div>
										</div>

										<!-- Primary Submit Footer -->
										<div class="frpc-footer-bar">
											<button type="button" id="cmdBtn" class="frpc-btn frpc-btn-primary" onclick="frpc_submit(1);">保存并应用</button>
											<button type="button" id="verifyBtn" class="frpc-btn frpc-btn-secondary" onclick="frpc_submit(4);" title="保存配置并调用 frpc verify 校验语法，不重启运行中的服务">仅校验配置</button>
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
</form>
<div id="footer"></div>

<!-- Submit / Verify Log Modal -->
<div id="frpc_submit_modal" class="frpc-modal-mask frpc-hidden">
	<div class="frpc-modal">
		<div class="frpc-modal-head">
			<div class="frpc-modal-title">
				<span id="frpc_submit_modal_title">Frpc 提交日志</span>
				<span id="frpc_submit_status_badge" class="frpc-badge frpc-badge-warn">执行中...</span>
			</div>
			<button type="button" class="frpc-modal-close" onclick="closeSubmitModal();" title="关闭">&times;</button>
		</div>
		<div class="frpc-modal-body">
			<div class="frpc-modal-note">实时显示本次配置校验与服务启停输出（自动隐藏内部控制标记）</div>
			<textarea id="frpc_submit_log_area" class="frpc-modal-textarea" readonly="readonly" spellcheck="false"></textarea>
		</div>
		<div class="frpc-modal-foot">
			<button type="button" class="frpc-btn frpc-btn-sm" onclick="copyTextarea('frpc_submit_log_area');">复制日志</button>
			<button type="button" class="frpc-btn frpc-btn-sm" onclick="downloadTextarea('frpc_submit_log_area', 'frpc_submit_log.txt');">下载日志</button>
			<button type="button" id="frpc_submit_close_btn" class="frpc-btn frpc-btn-primary frpc-btn-sm" onclick="closeSubmitModal();">关闭</button>
		</div>
	</div>
</div>

<!-- Config / Visitor / Run Log Viewer Modal -->
<div id="frpc_viewer_modal" class="frpc-modal-mask frpc-hidden">
	<div class="frpc-modal">
		<div class="frpc-modal-head">
			<div class="frpc-modal-title">
				<span id="frpc_viewer_title">配置预览</span>
			</div>
			<button type="button" class="frpc-modal-close" onclick="closeViewerModal();" title="关闭">&times;</button>
		</div>
		<div class="frpc-modal-body">
			<div id="frpc_viewer_note" class="frpc-modal-note"></div>
			<textarea id="frpc_viewer_area" class="frpc-modal-textarea" readonly="readonly" spellcheck="false"></textarea>
		</div>
		<div class="frpc-modal-foot">
			<button type="button" id="frpc_viewer_refresh_btn" class="frpc-btn frpc-btn-sm frpc-hidden" onclick="refreshRunLog();">刷新日志</button>
			<button type="button" id="frpc_viewer_clear_btn" class="frpc-btn frpc-btn-sm frpc-btn-danger frpc-hidden" onclick="clearRunLog();">清空日志</button>
			<button type="button" class="frpc-btn frpc-btn-sm" onclick="copyTextarea('frpc_viewer_area');">复制内容</button>
			<button type="button" class="frpc-btn frpc-btn-sm" onclick="downloadTextarea('frpc_viewer_area', current_viewer_filename);">下载文件</button>
			<button type="button" class="frpc-btn frpc-btn-primary frpc-btn-sm" onclick="closeViewerModal();">关闭</button>
		</div>
	</div>
</div>

<div id="frpc_toast" class="frpc-toast frpc-hidden"></div>
</body>
</html>
