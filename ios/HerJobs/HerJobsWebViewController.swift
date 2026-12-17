import UIKit
import WebKit
import SafariServices
import Network

final class HerJobsWebViewController: UIViewController, WKNavigationDelegate, WKUIDelegate, UITabBarDelegate {

    private enum Route {
        static let home = URL(string: "https://herjobs.in/")!
        static let jobs = URL(string: "https://herjobs.in/jobs")!
        static let categories = URL(string: "https://herjobs.in/categories")!
        static let resume = URL(string: "https://herjobs.in/user/resume")!
        static let userDashboard = URL(string: "https://herjobs.in/user/dashboard")!
        static let companyDashboard = URL(string: "https://herjobs.in/company/dashboard")!
        static let accountUrlKey = "herjobs_account_dashboard_url"
        static let savedSessionKey = "herjobs_saved_ci_session"
        static let internalHosts: Set<String> = ["herjobs.in", "www.herjobs.in"]
    }

    private let brandPink = UIColor(red: 237 / 255, green: 45 / 255, blue: 123 / 255, alpha: 1.0)
    private let brandInk = UIColor(red: 6 / 255, green: 20 / 255, blue: 33 / 255, alpha: 1.0)
    private let dividerColor = UIColor(red: 241 / 255, green: 228 / 255, blue: 235 / 255, alpha: 1.0)

    private static let perfBoostScript = #"""
        (function() {
            if (!document.getElementById('herjobs-perf-style')) {
                var s = document.createElement('style');
                s.id = 'herjobs-perf-style';
                s.textContent = `
                    html, body, * { scroll-behavior: auto !important; }
                    body { -webkit-overflow-scrolling: touch; }
                    img { content-visibility: auto; }
                    .animate__animated, .wow { animation: none !important; transition: none !important; }
                `;
                (document.head || document.documentElement).appendChild(s);
            }
            var imgs = document.getElementsByTagName('img');
            for (var i = 6; i < imgs.length; i++) {
                if (!imgs[i].hasAttribute('loading')) imgs[i].setAttribute('loading', 'lazy');
                if (!imgs[i].hasAttribute('decoding')) imgs[i].setAttribute('decoding', 'async');
            }
        })();
    """#

    private static let footerCleanupScript = #"""
        (function() {
            var existing = document.getElementById('herjobs-app-footer-style');
            if (!existing) {
                var style = document.createElement('style');
                style.id = 'herjobs-app-footer-style';
                style.textContent = `
                    body footer.footer1 {
                        background: linear-gradient(180deg, #FFF5F9 0%, #FFFFFF 100%) !important;
                        padding: 20px 16px 22px !important;
                        border-top: 1.5px solid #F7D3E3 !important;
                        margin-top: 16px !important;
                    }
                    body footer.footer1 .container,
                    body footer.footer1 .footer-btm,
                    body footer.footer1 .footer-btm > .row {
                        background: transparent !important;
                        max-width: 100% !important;
                        padding-left: 0 !important;
                        padding-right: 0 !important;
                    }
                    body footer.footer1 > .container > .row:first-child,
                    body footer.footer1 .footer-widget,
                    body footer.footer1 .footer-logo,
                    body footer.footer1 .support {
                        display: none !important;
                    }
                    body footer.footer1 .footer-btm {
                        padding: 0 !important;
                        display: flex !important;
                        flex-direction: column !important;
                        align-items: center !important;
                        gap: 14px !important;
                    }
                    body footer.footer1 .footer-btm > .row {
                        width: 100% !important;
                        margin: 0 !important;
                        border-top: none !important;
                        justify-content: center !important;
                        text-align: center !important;
                    }
                    body footer.footer1 .footer-btm > .row:first-of-type {
                        order: 2 !important;
                    }
                    body footer.footer1 .footer-btm > .row.border-top {
                        order: 1 !important;
                        display: flex !important;
                        flex-direction: column !important;
                        align-items: center !important;
                        gap: 14px !important;
                    }
                    body footer.footer1 .footer-btm > .row.border-top > div:first-child {
                        order: 2 !important;
                    }
                    body footer.footer1 .footer-btm > .row.border-top > div:last-child {
                        order: 1 !important;
                    }
                    body footer.footer1 .footer-btm .social-area {
                        display: flex !important;
                        flex-direction: column !important;
                        align-items: center !important;
                        justify-content: center !important;
                        padding: 0 !important;
                        gap: 10px !important;
                    }
                    body footer.footer1 .footer-btm .social-area h6 {
                        font-size: 13px !important;
                        font-weight: 700 !important;
                        letter-spacing: 0.4px !important;
                        color: #061421 !important;
                        line-height: 1.3 !important;
                        margin: 0 !important;
                    }
                    body footer.footer1 .footer-btm .social-area ul {
                        padding-left: 0 !important;
                        gap: 12px !important;
                        justify-content: center !important;
                    }
                    body footer.footer1 .footer-btm .social-area ul li a {
                        width: 38px !important;
                        height: 38px !important;
                        border-radius: 50% !important;
                        border: 1.5px solid #F4B4D0 !important;
                        background: #FFFFFF !important;
                        box-shadow: 0 3px 10px rgba(237, 45, 123, 0.12) !important;
                    }
                    body footer.footer1 .footer-btm .social-area ul li a i {
                        font-size: 17px !important;
                        color: #ED2D7B !important;
                    }
                    body footer.footer1 .footer-btm .footer-btm-menu {
                        padding: 0 !important;
                        border: none !important;
                        width: 100% !important;
                    }
                    body footer.footer1 .footer-btm .footer-btm-menu ul {
                        justify-content: center !important;
                        gap: 10px !important;
                        padding: 0 !important;
                    }
                    body footer.footer1 .footer-btm .footer-btm-menu ul li a {
                        display: inline-block !important;
                        font-size: 12.5px !important;
                        color: #374151 !important;
                        font-weight: 600 !important;
                        text-decoration: none !important;
                        background: #FFFFFF !important;
                        border: 1px solid #F0D6E2 !important;
                        border-radius: 20px !important;
                        padding: 6px 14px !important;
                        box-shadow: 0 2px 6px rgba(6, 20, 33, 0.04) !important;
                    }
                    body footer.footer1 .footer-btm .copyright-area {
                        padding-top: 2px !important;
                    }
                    body footer.footer1 .footer-btm .copyright-area p {
                        font-size: 12px !important;
                        line-height: 1.5 !important;
                        color: #6B7280 !important;
                        text-align: center !important;
                    }
                    body footer.footer1 .footer-btm .copyright-area p a {
                        color: #ED2D7B !important;
                        font-weight: 700 !important;
                    }
                    .float1 {
                        width: 48px !important;
                        height: 48px !important;
                        bottom: 16px !important;
                        right: 12px !important;
                    }
                `;
                (document.body || document.documentElement).appendChild(style);
            } else if (document.body && existing.parentNode !== document.body) {
                document.body.appendChild(existing);
            }
            var support = document.querySelector('footer.footer1 .support');
            if (support && support.parentElement) {
                support.parentElement.style.setProperty('display', 'none', 'important');
            }
        })();
    """#

    private static let iosComplianceScript = #"""
        (function() {
            if (!document.getElementById('herjobs-ios-compliance-style')) {
                var style = document.createElement('style');
                style.id = 'herjobs-ios-compliance-style';
                style.textContent = `
                    a[href*="/pricing"],
                    a[href*="/Pricing"],
                    a[href*="/company"],
                    a[href*="/recruiter"],
                    a[href*="/employer"],
                    a[href*="/Employer"],
                    a[href*="/payment"],
                    a[href*="/checkout"],
                    a[href*="/plan"],
                    .post-job-btn,
                    #recruiter_login,
                    [data-bs-target="#recruiter_login"],
                    form[action*="/company"],
                    form[action*="register_employeer"],
                    form[action*="razorpay"] {
                        display: none !important;
                    }
                `;
                (document.head || document.documentElement).appendChild(style);
            }
            var blockedSelector = 'a[href*="/pricing"], a[href*="/Pricing"], a[href*="/company"], a[href*="/recruiter"], a[href*="/employer"], a[href*="/Employer"], a[href*="/payment"], a[href*="/checkout"], a[href*="/plan"]';
            var links = document.querySelectorAll(blockedSelector);
            for (var i = 0; i < links.length; i++) {
                var li = links[i].closest('li');
                if (li && li.children.length <= 2) {
                    li.style.setProperty('display', 'none', 'important');
                }
            }
            var allAnchors = document.querySelectorAll('header a, nav a, footer a, .main-menu a, .mobile-menu a');
            for (var j = 0; j < allAnchors.length; j++) {
                var txt = (allAnchors[j].textContent || '').trim().toLowerCase();
                if (txt.indexOf('employeer') !== -1 || txt.indexOf('employer') !== -1 || txt.indexOf('recruiter') !== -1 || txt.indexOf('post free job') !== -1 || txt.indexOf('post a job') !== -1 || txt === 'pricing' || txt.indexOf('start hiring') !== -1) {
                    allAnchors[j].style.setProperty('display', 'none', 'important');
                    var parentLi = allAnchors[j].closest('li');
                    if (parentLi && parentLi.children.length <= 2) {
                        parentLi.style.setProperty('display', 'none', 'important');
                    }
                }
            }
        })();
    """#

    private static let categoriesEnhanceScript = #"""
        (function() {
            if (location.pathname.toLowerCase().indexOf('/categories') !== 0) return;

            if (!document.getElementById('herjobs-cat-style')) {
                var style = document.createElement('style');
                style.id = 'herjobs-cat-style';
                style.textContent = `
                    .category-listing-area {
                        padding-top: 14px !important;
                        padding-bottom: 24px !important;
                        margin-bottom: 0 !important;
                        background: #FAF9FB !important;
                    }
                    .category-listing-area > .container > hr,
                    .category-listing-area .col-lg-12 > .col-md-12 > hr {
                        display: none !important;
                    }
                    .hj-cat-hero {
                        background: linear-gradient(145deg, #FFF0F6 0%, #FFFFFF 100%) !important;
                        border: 1.5px solid #F6D2E3 !important;
                        border-radius: 20px !important;
                        padding: 18px 16px 16px !important;
                        margin-bottom: 14px !important;
                        box-shadow: 0 6px 20px rgba(237, 45, 123, 0.07) !important;
                    }
                    .hj-cat-eyebrow {
                        display: inline-block !important;
                        font-size: 10.5px !important;
                        font-weight: 700 !important;
                        letter-spacing: 0.9px !important;
                        text-transform: uppercase !important;
                        color: #ED2D7B !important;
                        background: #FFE4F0 !important;
                        padding: 4px 10px !important;
                        border-radius: 20px !important;
                        margin-bottom: 8px !important;
                    }
                    .hj-cat-hero h1 {
                        font-size: 24px !important;
                        font-weight: 800 !important;
                        color: #061421 !important;
                        margin: 0 0 4px 0 !important;
                        line-height: 1.2 !important;
                    }
                    .hj-cat-subtitle {
                        font-size: 13px !important;
                        color: #64748B !important;
                        margin: 0 0 14px 0 !important;
                    }
                    .hj-cat-hero form .row {
                        display: flex !important;
                        flex-wrap: nowrap !important;
                        align-items: center !important;
                        gap: 8px !important;
                        margin: 0 !important;
                    }
                    .hj-cat-hero form .col-md-8 {
                        flex: 1 1 auto !important;
                        width: auto !important;
                        padding: 0 !important;
                    }
                    .hj-cat-hero form .col-md-4 {
                        flex: 0 0 auto !important;
                        width: auto !important;
                        padding: 0 !important;
                    }
                    .hj-cat-hero .form-inner.category {
                        margin: 0 !important;
                    }
                    .hj-cat-hero input[name="search"] {
                        width: 100% !important;
                        height: 44px !important;
                        border-radius: 13px !important;
                        border: 1.5px solid #E9D8E2 !important;
                        background: #FFFFFF !important;
                        padding: 0 14px !important;
                        font-size: 14px !important;
                        color: #061421 !important;
                        box-shadow: 0 2px 8px rgba(6, 20, 33, 0.03) !important;
                    }
                    .hj-cat-hero input[name="search"]:focus {
                        border-color: #ED2D7B !important;
                        outline: none !important;
                    }
                    .hj-cat-hero button[name="main_search"] {
                        height: 44px !important;
                        padding: 0 16px !important;
                        border-radius: 13px !important;
                        background: linear-gradient(135deg, #ED2D7B, #D81B68) !important;
                        color: #FFFFFF !important;
                        font-weight: 700 !important;
                        font-size: 13.5px !important;
                        border: none !important;
                        box-shadow: 0 4px 12px rgba(237, 45, 123, 0.25) !important;
                        display: inline-flex !important;
                        align-items: center !important;
                        gap: 6px !important;
                        white-space: nowrap !important;
                    }
                    .hj-cat-filters {
                        display: flex !important;
                        gap: 8px !important;
                        margin-top: 12px !important;
                        flex-wrap: wrap !important;
                    }
                    .hj-filter-chip {
                        font-size: 12.5px !important;
                        font-weight: 600 !important;
                        padding: 7px 14px !important;
                        border-radius: 20px !important;
                        border: 1.5px solid #EBD7E2 !important;
                        background: #FFFFFF !important;
                        color: #475569 !important;
                        cursor: pointer !important;
                    }
                    .hj-filter-chip.active {
                        background: #ED2D7B !important;
                        border-color: #ED2D7B !important;
                        color: #FFFFFF !important;
                        box-shadow: 0 3px 10px rgba(237, 45, 123, 0.22) !important;
                    }
                    .hj-cat-card {
                        background: #FFFFFF !important;
                        border: 1px solid #EFE2EA !important;
                        border-radius: 16px !important;
                        margin-bottom: 11px !important;
                        padding: 0 !important;
                        overflow: hidden !important;
                        box-shadow: 0 3px 14px rgba(6, 20, 33, 0.04) !important;
                        content-visibility: auto !important;
                        contain-intrinsic-size: 0 68px !important;
                    }
                    .hj-cat-header {
                        display: flex !important;
                        align-items: center !important;
                        gap: 12px !important;
                        padding: 13px 14px !important;
                        cursor: pointer !important;
                        user-select: none !important;
                    }
                    .hj-cat-icon {
                        width: 40px !important;
                        height: 40px !important;
                        border-radius: 12px !important;
                        background: linear-gradient(135deg, #FFF0F6, #FFE0EE) !important;
                        color: #ED2D7B !important;
                        font-weight: 800 !important;
                        font-size: 15px !important;
                        display: flex !important;
                        align-items: center !important;
                        justify-content: center !important;
                        flex-shrink: 0 !important;
                        border: 1px solid #FAD0E2 !important;
                    }
                    .hj-cat-meta {
                        flex: 1 1 auto !important;
                        min-width: 0 !important;
                    }
                    .hj-cat-title {
                        font-size: 14.5px !important;
                        font-weight: 700 !important;
                        color: #061421 !important;
                        margin: 0 !important;
                        line-height: 1.3 !important;
                    }
                    .hj-cat-roles-count {
                        font-size: 12px !important;
                        color: #64748B !important;
                        margin-top: 2px !important;
                    }
                    .hj-cat-badge {
                        font-size: 11.5px !important;
                        font-weight: 700 !important;
                        padding: 4px 10px !important;
                        border-radius: 20px !important;
                        white-space: nowrap !important;
                        flex-shrink: 0 !important;
                    }
                    .hj-cat-badge.has-jobs {
                        background: #FFE6F1 !important;
                        color: #ED2D7B !important;
                    }
                    .hj-cat-badge.no-jobs {
                        background: #F1F5F9 !important;
                        color: #64748B !important;
                    }
                    .hj-cat-chevron {
                        width: 24px !important;
                        height: 24px !important;
                        border-radius: 50% !important;
                        background: #F8FAFC !important;
                        color: #64748B !important;
                        display: flex !important;
                        align-items: center !important;
                        justify-content: center !important;
                        font-size: 12px !important;
                        transition: transform 0.2s ease !important;
                        flex-shrink: 0 !important;
                    }
                    .hj-cat-card.open .hj-cat-chevron {
                        transform: rotate(180deg) !important;
                        background: #FFF0F6 !important;
                        color: #ED2D7B !important;
                    }
                    .hj-cat-body {
                        display: none !important;
                        padding: 2px 14px 14px 14px !important;
                        border-top: 1px solid #F6EBF1 !important;
                        background: #FCFAFB !important;
                    }
                    .hj-cat-card.open .hj-cat-body {
                        display: block !important;
                    }
                    .hj-cat-viewall {
                        display: flex !important;
                        align-items: center !important;
                        justify-content: space-between !important;
                        margin: 10px 0 10px 0 !important;
                        padding: 9px 13px !important;
                        border-radius: 11px !important;
                        background: linear-gradient(135deg, #ED2D7B, #D81B68) !important;
                        color: #FFFFFF !important;
                        font-size: 13px !important;
                        font-weight: 700 !important;
                        text-decoration: none !important;
                    }
                    .hj-cat-chips {
                        display: flex !important;
                        flex-wrap: wrap !important;
                        gap: 8px !important;
                        margin: 0 !important;
                    }
                    .hj-cat-chips > .col-md-4 {
                        width: auto !important;
                        flex: 0 1 auto !important;
                        padding: 0 !important;
                    }
                    .hj-role-chip {
                        display: inline-flex !important;
                        align-items: center !important;
                        gap: 6px !important;
                        padding: 7px 11px !important;
                        border-radius: 11px !important;
                        background: #FFFFFF !important;
                        border: 1px solid #E6E9F0 !important;
                        color: #1E293B !important;
                        font-size: 12.5px !important;
                        font-weight: 500 !important;
                        text-decoration: none !important;
                        box-shadow: 0 1px 4px rgba(6, 20, 33, 0.03) !important;
                    }
                    .hj-role-chip.has-jobs {
                        background: #FFF5F9 !important;
                        border-color: #F6C5DB !important;
                        color: #061421 !important;
                        font-weight: 600 !important;
                    }
                    .hj-role-count {
                        font-size: 11px !important;
                        font-weight: 700 !important;
                        padding: 1px 6px !important;
                        border-radius: 10px !important;
                        background: #F1F5F9 !important;
                        color: #64748B !important;
                    }
                    .hj-role-chip.has-jobs .hj-role-count {
                        background: #ED2D7B !important;
                        color: #FFFFFF !important;
                    }
                    .hj-empty-state {
                        text-align: center !important;
                        padding: 32px 16px !important;
                        color: #64748B !important;
                        font-size: 14px !important;
                        background: #FFFFFF !important;
                        border-radius: 16px !important;
                        border: 1px dashed #E9D5E0 !important;
                        display: none !important;
                    }
                `;
                (document.body || document.documentElement).appendChild(style);
            }

            var area = document.querySelector('.category-listing-area');
            if (!area || area.dataset.hjEnhanced === '1') return;
            var listCol = area.querySelector('.col-lg-12');
            if (!listCol) return;

            var rawCards = Array.prototype.slice.call(listCol.children).filter(function(el) {
                return el.classList && el.classList.contains('col-md-12');
            });
            if (!rawCards.length) return;
            area.dataset.hjEnhanced = '1';

            var heroRow = area.querySelector('.container > .row:first-child');
            if (heroRow) {
                heroRow.className = 'hj-cat-hero';
                var h1 = heroRow.querySelector('h1');
                if (h1 && !heroRow.querySelector('.hj-cat-eyebrow')) {
                    var eyebrow = document.createElement('div');
                    eyebrow.className = 'hj-cat-eyebrow';
                    eyebrow.textContent = 'Explore Opportunities';
                    var sub = document.createElement('p');
                    sub.className = 'hj-cat-subtitle';
                    sub.textContent = 'Browse ' + rawCards.length + ' career domains & verified roles';
                    h1.parentElement.insertBefore(eyebrow, h1);
                    h1.parentElement.appendChild(sub);
                }
                var filterBar = document.createElement('div');
                filterBar.className = 'hj-cat-filters';
                filterBar.innerHTML =
                    '<button type="button" class="hj-filter-chip active" data-filter="all">All Categories (' + rawCards.length + ')</button>' +
                    '<button type="button" class="hj-filter-chip" data-filter="active">Hiring Now</button>';
                heroRow.appendChild(filterBar);
            }

            var activeCountTotal = 0;
            var openedFirstActive = false;

            rawCards.forEach(function(card) {
                var topLink = card.querySelector(':scope > a');
                var h4 = topLink ? topLink.querySelector('h4') : card.querySelector('h4');
                var rolesRow = card.querySelector(':scope > .row');
                if (!h4) return;

                var rawTitle = h4.textContent.replace(/\s+/g, ' ').trim();
                var match = rawTitle.match(/^(.*?)\s*\((\d+)\)\s*$/);
                var cleanName = match ? match[1].trim() : rawTitle;
                var jobCount = match ? parseInt(match[2], 10) : 0;
                if (jobCount > 0) activeCountTotal++;

                var href = topLink ? topLink.getAttribute('href') : '#';
                var initials = cleanName.split(/[\s\/&]+/).filter(Boolean).slice(0, 2).map(function(w) {
                    return w.charAt(0).toUpperCase();
                }).join('') || 'HJ';

                var roleCols = rolesRow ? Array.prototype.slice.call(rolesRow.querySelectorAll('.col-md-4')) : [];

                card.className = 'hj-cat-card';
                card.dataset.jobs = String(jobCount);
                card.dataset.searchText = (cleanName + ' ' + roleCols.map(function(c) { return c.textContent; }).join(' ')).toLowerCase();

                var header = document.createElement('div');
                header.className = 'hj-cat-header';
                header.innerHTML =
                    '<div class="hj-cat-icon">' + initials + '</div>' +
                    '<div class="hj-cat-meta">' +
                        '<div class="hj-cat-title"></div>' +
                        '<div class="hj-cat-roles-count">' + roleCols.length + ' specializations</div>' +
                    '</div>' +
                    '<span class="hj-cat-badge ' + (jobCount > 0 ? 'has-jobs' : 'no-jobs') + '">' +
                        (jobCount > 0 ? (jobCount + (jobCount === 1 ? ' Job' : ' Jobs')) : '0 Jobs') +
                    '</span>' +
                    '<span class="hj-cat-chevron">&#9662;</span>';
                header.querySelector('.hj-cat-title').textContent = cleanName;

                var body = document.createElement('div');
                body.className = 'hj-cat-body';

                var viewAll = document.createElement('a');
                viewAll.className = 'hj-cat-viewall';
                viewAll.href = href;
                var viewTxt = document.createElement('span');
                viewTxt.textContent = 'View ' + cleanName + ' Jobs';
                var viewArrow = document.createElement('span');
                viewArrow.textContent = '\u2192';
                viewAll.appendChild(viewTxt);
                viewAll.appendChild(viewArrow);
                body.appendChild(viewAll);

                if (rolesRow) {
                    rolesRow.className = 'hj-cat-chips';
                    roleCols.forEach(function(col) {
                        var a = col.querySelector('a');
                        var h6 = col.querySelector('h6');
                        if (!a || !h6) return;
                        var roleTxt = h6.textContent.replace(/\s+/g, ' ').trim();
                        var rm = roleTxt.match(/^(.*?)\s*\((\d+)\)\s*$/);
                        var rName = rm ? rm[1].replace(/^\//, '').trim() : roleTxt;
                        var rCnt = rm ? parseInt(rm[2], 10) : 0;

                        a.className = 'hj-role-chip' + (rCnt > 0 ? ' has-jobs' : '');
                        a.innerHTML = '';
                        var nameSpan = document.createElement('span');
                        nameSpan.textContent = rName;
                        var cntSpan = document.createElement('span');
                        cntSpan.className = 'hj-role-count';
                        cntSpan.textContent = String(rCnt);
                        a.appendChild(nameSpan);
                        a.appendChild(cntSpan);
                    });
                    body.appendChild(rolesRow);
                }

                card.innerHTML = '';
                card.appendChild(header);
                card.appendChild(body);

                if (jobCount > 0 && !openedFirstActive) {
                    card.classList.add('open');
                    openedFirstActive = true;
                }

                header.addEventListener('click', function() {
                    card.classList.toggle('open');
                });
            });

            var activeBtn = area.querySelector('.hj-filter-chip[data-filter="active"]');
            if (activeBtn) {
                activeBtn.textContent = 'Hiring Now (' + activeCountTotal + ')';
            }

            var emptyMsg = document.createElement('div');
            emptyMsg.className = 'hj-empty-state';
            emptyMsg.textContent = 'No matching categories found. Try another keyword.';
            listCol.appendChild(emptyMsg);

            var currentFilter = 'all';
            var searchInput = area.querySelector('input[name="search"]');

            function applyFilters() {
                var q = searchInput ? searchInput.value.trim().toLowerCase() : '';
                var visible = 0;
                rawCards.forEach(function(card) {
                    var jobs = parseInt(card.dataset.jobs || '0', 10);
                    var matchesFilter = (currentFilter === 'all') || (jobs > 0);
                    var matchesQuery = !q || (card.dataset.searchText || '').indexOf(q) !== -1;
                    var show = matchesFilter && matchesQuery;
                    card.style.setProperty('display', show ? 'block' : 'none', 'important');
                    if (show) {
                        visible++;
                        if (q) card.classList.add('open');
                    }
                });
                emptyMsg.style.setProperty('display', visible === 0 ? 'block' : 'none', 'important');
            }

            var filterBtns = area.querySelectorAll('.hj-filter-chip');
            filterBtns.forEach(function(btn) {
                btn.addEventListener('click', function() {
                    filterBtns.forEach(function(b) { b.classList.remove('active'); });
                    btn.classList.add('active');
                    currentFilter = btn.dataset.filter || 'all';
                    applyFilters();
                });
            });

            if (searchInput) {
                searchInput.setAttribute('placeholder', 'Search category or role (e.g. HR, Design, Admin)');
                searchInput.addEventListener('input', applyFilters);
            }
        })();
    """#

    private var webView: WKWebView!
    private let progressView = UIProgressView(progressViewStyle: .bar)
    private let refreshControl = UIRefreshControl()
    private let tabBar = UITabBar()
    private let splashOverlay = UIView()
    private let offlineOverlay = UIView()
    private let offlineTitleLabel = UILabel()
    private let offlineSubtitleLabel = UILabel()
    private var progressObservation: NSKeyValueObservation?
    private var urlObservation: NSKeyValueObservation?
    private let pathMonitor = NWPathMonitor()
    private var isConnected = true
    private var splashDismissed = false
    private var hasMainFrameError = false
    private let initialURL: URL?
    private let isModalPortal: Bool

    init(initialURL: URL? = nil, isModalPortal: Bool = false) {
        self.initialURL = initialURL
        self.isModalPortal = isModalPortal
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .white

        configureNetworkMonitor()
        configureWebView()
        configureProgressView()
        if !isModalPortal {
            configureTabBar()
        } else {
            tabBar.isHidden = true
            splashDismissed = true
            splashOverlay.isHidden = true
        }
        configureOfflineOverlay()
        configureSplashOverlay()
        layoutViews()

        if !isModalPortal {
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.6) { [weak self] in
                self?.dismissSplashOverlay()
            }
        }

        restorePersistedSessionIfNeeded { [weak self] in
            guard let self = self else { return }
            if let initialURL = self.initialURL {
                self.loadURL(initialURL)
            } else if let overrideStr = UserDefaults.standard.string(forKey: "startUrl"),
               let overrideURL = URL(string: overrideStr),
               overrideURL.host?.contains("herjobs.in") == true {
                self.syncTabBar(with: overrideURL)
                self.loadURL(overrideURL)
            } else {
                self.loadURL(Route.home)
            }
        }
    }

    private func restorePersistedSessionIfNeeded(completion: @escaping () -> Void) {
        let store = webView.configuration.websiteDataStore.httpCookieStore
        store.getAllCookies { cookies in
            let hasSession = cookies.contains { $0.name == "ci_session" && $0.domain.contains("herjobs.in") }
            if hasSession {
                DispatchQueue.main.async { completion() }
                return
            }
            guard let savedValue = UserDefaults.standard.string(forKey: Route.savedSessionKey),
                  !savedValue.isEmpty,
                  let cookie = HTTPCookie(properties: [
                      .domain: "herjobs.in",
                      .path: "/",
                      .name: "ci_session",
                      .value: savedValue,
                      .secure: "TRUE",
                      .expires: Date().addingTimeInterval(2592000)
                  ]) else {
                DispatchQueue.main.async { completion() }
                return
            }
            store.setCookie(cookie) {
                DispatchQueue.main.async { completion() }
            }
        }
    }

    deinit {
        pathMonitor.cancel()
        progressObservation?.invalidate()
        urlObservation?.invalidate()
    }

    private func configureNetworkMonitor() {
        pathMonitor.pathUpdateHandler = { [weak self] path in
            DispatchQueue.main.async {
                self?.isConnected = (path.status == .satisfied)
            }
        }
        pathMonitor.start(queue: DispatchQueue(label: "in.herjobs.app.network"))
    }

    private func configureWebView() {
        let config = WKWebViewConfiguration()
        config.websiteDataStore = .default()
        config.allowsInlineMediaPlayback = true
        config.preferences.javaScriptCanOpenWindowsAutomatically = true
        let userContentController = WKUserContentController()
        let perfScript = WKUserScript(
            source: Self.perfBoostScript,
            injectionTime: .atDocumentEnd,
            forMainFrameOnly: true
        )
        let footerScript = WKUserScript(
            source: Self.footerCleanupScript,
            injectionTime: .atDocumentEnd,
            forMainFrameOnly: true
        )
        let categoriesScript = WKUserScript(
            source: Self.categoriesEnhanceScript,
            injectionTime: .atDocumentEnd,
            forMainFrameOnly: true
        )
        let complianceScript = WKUserScript(
            source: Self.iosComplianceScript,
            injectionTime: .atDocumentEnd,
            forMainFrameOnly: true
        )
        userContentController.addUserScript(perfScript)
        userContentController.addUserScript(footerScript)
        userContentController.addUserScript(categoriesScript)
        userContentController.addUserScript(complianceScript)
        config.userContentController = userContentController

        webView = WKWebView(frame: .zero, configuration: config)
        webView.navigationDelegate = self
        webView.uiDelegate = self
        webView.allowsBackForwardNavigationGestures = true
        webView.backgroundColor = .white
        webView.isOpaque = false
        webView.customUserAgent = (webView.value(forKey: "userAgent") as? String ?? "Mozilla/5.0") + " HerJobsApp/1.0"

        refreshControl.tintColor = brandPink
        refreshControl.addTarget(self, action: #selector(handleRefresh), for: .valueChanged)
        webView.scrollView.refreshControl = refreshControl

        progressObservation = webView.observe(\.estimatedProgress, options: [.new]) { [weak self] webView, _ in
            guard let self = self else { return }
            let progress = Float(webView.estimatedProgress)
            if progress >= 0.45 {
                self.dismissSplashOverlay()
            }
            self.progressView.isHidden = progress >= 1.0
            self.progressView.setProgress(progress, animated: true)
        }

        urlObservation = webView.observe(\.url, options: [.new]) { [weak self] webView, _ in
            guard let url = webView.url else { return }
            self?.syncTabBar(with: url)
        }
    }

    private func configureProgressView() {
        progressView.trackTintColor = brandPink.withAlphaComponent(0.15)
        progressView.progressTintColor = brandPink
        progressView.isHidden = true
    }

    private func configureTabBar() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = .white
        appearance.shadowColor = .clear

        let normalAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 10.5, weight: .medium),
            .foregroundColor: UIColor(red: 100 / 255, green: 116 / 255, blue: 139 / 255, alpha: 1.0)
        ]
        let selectedAttrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 11, weight: .bold),
            .foregroundColor: brandPink
        ]
        appearance.stackedLayoutAppearance.normal.titleTextAttributes = normalAttrs
        appearance.stackedLayoutAppearance.selected.titleTextAttributes = selectedAttrs
        appearance.stackedLayoutAppearance.normal.iconColor = UIColor(red: 100 / 255, green: 116 / 255, blue: 139 / 255, alpha: 1.0)
        appearance.stackedLayoutAppearance.selected.iconColor = brandPink

        tabBar.standardAppearance = appearance
        if #available(iOS 15.0, *) {
            tabBar.scrollEdgeAppearance = appearance
        }
        tabBar.tintColor = brandPink
        tabBar.unselectedItemTintColor = UIColor(red: 100 / 255, green: 116 / 255, blue: 139 / 255, alpha: 1.0)
        tabBar.layer.cornerRadius = 22
        tabBar.layer.maskedCorners = [.layerMinXMinYCorner, .layerMaxXMinYCorner]
        tabBar.layer.shadowColor = UIColor.black.cgColor
        tabBar.layer.shadowOpacity = 0.08
        tabBar.layer.shadowRadius = 12
        tabBar.layer.shadowOffset = CGSize(width: 0, height: -3)
        tabBar.delegate = self

        let items = [
            UITabBarItem(title: "Home", image: UIImage(systemName: "house"), selectedImage: UIImage(systemName: "house.fill")),
            UITabBarItem(title: "Jobs", image: UIImage(systemName: "briefcase"), selectedImage: UIImage(systemName: "briefcase.fill")),
            UITabBarItem(title: "Categories", image: UIImage(systemName: "square.grid.2x2"), selectedImage: UIImage(systemName: "square.grid.2x2.fill")),
            UITabBarItem(title: "Resume", image: UIImage(systemName: "doc.text"), selectedImage: UIImage(systemName: "doc.text.fill")),
            UITabBarItem(title: "Account", image: UIImage(systemName: "person.crop.circle"), selectedImage: UIImage(systemName: "person.crop.circle.fill"))
        ]
        for (index, item) in items.enumerated() {
            item.tag = index
        }
        tabBar.items = items
        tabBar.selectedItem = items[0]
    }

    private func configureSplashOverlay() {
        splashOverlay.backgroundColor = .white
        let logo = UIImageView(image: UIImage(named: "LaunchLogo"))
        logo.contentMode = .scaleAspectFit
        logo.translatesAutoresizingMaskIntoConstraints = false

        let spinner = UIActivityIndicatorView(style: .medium)
        spinner.color = brandPink
        spinner.startAnimating()
        spinner.translatesAutoresizingMaskIntoConstraints = false

        splashOverlay.addSubview(logo)
        splashOverlay.addSubview(spinner)

        NSLayoutConstraint.activate([
            logo.centerXAnchor.constraint(equalTo: splashOverlay.centerXAnchor),
            logo.centerYAnchor.constraint(equalTo: splashOverlay.centerYAnchor, constant: -16),
            logo.widthAnchor.constraint(equalToConstant: 240),
            logo.heightAnchor.constraint(equalToConstant: 110),
            spinner.topAnchor.constraint(equalTo: logo.bottomAnchor, constant: 20),
            spinner.centerXAnchor.constraint(equalTo: splashOverlay.centerXAnchor)
        ])
    }

    private func configureOfflineOverlay() {
        offlineOverlay.backgroundColor = .white
        offlineOverlay.isHidden = true

        let icon = UIImageView(image: UIImage(systemName: "wifi.slash"))
        icon.tintColor = brandPink
        icon.contentMode = .scaleAspectFit
        icon.translatesAutoresizingMaskIntoConstraints = false

        offlineTitleLabel.text = "No Internet Connection"
        offlineTitleLabel.font = .systemFont(ofSize: 20, weight: .bold)
        offlineTitleLabel.textColor = brandInk
        offlineTitleLabel.textAlignment = .center
        offlineTitleLabel.translatesAutoresizingMaskIntoConstraints = false

        offlineSubtitleLabel.text = "Please check your Wi-Fi or mobile data connection and try again."
        offlineSubtitleLabel.font = .systemFont(ofSize: 14, weight: .regular)
        offlineSubtitleLabel.textColor = .secondaryLabel
        offlineSubtitleLabel.textAlignment = .center
        offlineSubtitleLabel.numberOfLines = 0
        offlineSubtitleLabel.translatesAutoresizingMaskIntoConstraints = false

        var buttonConfig = UIButton.Configuration.filled()
        buttonConfig.title = "Try Again"
        buttonConfig.baseBackgroundColor = brandPink
        buttonConfig.baseForegroundColor = .white
        buttonConfig.cornerStyle = .capsule
        buttonConfig.contentInsets = NSDirectionalEdgeInsets(top: 12, leading: 28, bottom: 12, trailing: 28)

        let retryButton = UIButton(configuration: buttonConfig)
        retryButton.addTarget(self, action: #selector(handleRetry), for: .touchUpInside)
        retryButton.translatesAutoresizingMaskIntoConstraints = false

        offlineOverlay.addSubview(icon)
        offlineOverlay.addSubview(offlineTitleLabel)
        offlineOverlay.addSubview(offlineSubtitleLabel)
        offlineOverlay.addSubview(retryButton)

        NSLayoutConstraint.activate([
            icon.centerXAnchor.constraint(equalTo: offlineOverlay.centerXAnchor),
            icon.centerYAnchor.constraint(equalTo: offlineOverlay.centerYAnchor, constant: -70),
            icon.widthAnchor.constraint(equalToConstant: 72),
            icon.heightAnchor.constraint(equalToConstant: 72),

            offlineTitleLabel.topAnchor.constraint(equalTo: icon.bottomAnchor, constant: 18),
            offlineTitleLabel.leadingAnchor.constraint(equalTo: offlineOverlay.leadingAnchor, constant: 32),
            offlineTitleLabel.trailingAnchor.constraint(equalTo: offlineOverlay.trailingAnchor, constant: -32),

            offlineSubtitleLabel.topAnchor.constraint(equalTo: offlineTitleLabel.bottomAnchor, constant: 8),
            offlineSubtitleLabel.leadingAnchor.constraint(equalTo: offlineOverlay.leadingAnchor, constant: 32),
            offlineSubtitleLabel.trailingAnchor.constraint(equalTo: offlineOverlay.trailingAnchor, constant: -32),

            retryButton.topAnchor.constraint(equalTo: offlineSubtitleLabel.bottomAnchor, constant: 24),
            retryButton.centerXAnchor.constraint(equalTo: offlineOverlay.centerXAnchor)
        ])
    }

    private func layoutViews() {
        var subviews: [UIView] = [webView, progressView, offlineOverlay]
        if !isModalPortal {
            subviews.append(tabBar)
            subviews.append(splashOverlay)
        }
        subviews.forEach {
            $0.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview($0)
        }

        let safe = view.safeAreaLayoutGuide
        let contentBottom = isModalPortal ? view.bottomAnchor : tabBar.topAnchor
        var constraints: [NSLayoutConstraint] = [
            progressView.topAnchor.constraint(equalTo: safe.topAnchor),
            progressView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            progressView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            progressView.heightAnchor.constraint(equalToConstant: 2.5),

            webView.topAnchor.constraint(equalTo: safe.topAnchor),
            webView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            webView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            webView.bottomAnchor.constraint(equalTo: contentBottom),

            offlineOverlay.topAnchor.constraint(equalTo: safe.topAnchor),
            offlineOverlay.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            offlineOverlay.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            offlineOverlay.bottomAnchor.constraint(equalTo: contentBottom)
        ]

        if !isModalPortal {
            constraints.append(contentsOf: [
                tabBar.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                tabBar.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                tabBar.bottomAnchor.constraint(equalTo: safe.bottomAnchor),

                splashOverlay.topAnchor.constraint(equalTo: view.topAnchor),
                splashOverlay.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                splashOverlay.trailingAnchor.constraint(equalTo: view.trailingAnchor),
                splashOverlay.bottomAnchor.constraint(equalTo: view.bottomAnchor)
            ])
        }

        NSLayoutConstraint.activate(constraints)
    }

    func navigateBack() {
        if webView.canGoBack { webView.goBack() }
    }

    func navigateForward() {
        if webView.canGoForward { webView.goForward() }
    }

    func reloadPage() {
        handleRefresh()
    }

    private func loadURL(_ url: URL) {
        if !isConnected {
            dismissSplashOverlay()
            showFallbackOverlay(isServerError: false)
            return
        }
        offlineOverlay.isHidden = true
        webView.load(URLRequest(url: url))
    }

    private func dismissSplashOverlay() {
        guard !splashDismissed else { return }
        splashDismissed = true
        UIView.animate(withDuration: 0.25, animations: {
            self.splashOverlay.alpha = 0
        }, completion: { _ in
            self.splashOverlay.isHidden = true
        })
    }

    private func syncTabBar(with url: URL) {
        let path = url.path.lowercased()
        let index: Int?
        if path.isEmpty || path == "/" {
            index = 0
        } else if path.hasPrefix("/jobs") {
            index = 1
        } else if path.hasPrefix("/categories") || path.hasPrefix("/job_locations") {
            index = 2
        } else if path.hasPrefix("/user/resume") {
            index = 3
        } else if path.hasPrefix("/login") || path.hasPrefix("/register") ||
            path.hasPrefix("/recruiter_login") || path.hasPrefix("/recruiter_register") ||
            path.hasPrefix("/user") || path.hasPrefix("/company") {
            index = 4
        } else {
            index = nil
        }
        if let idx = index, let items = tabBar.items, idx < items.count {
            tabBar.selectedItem = items[idx]
        }
    }

    @objc private func handleRefresh() {
        if isConnected {
            offlineOverlay.isHidden = true
            webView.reload()
        } else {
            refreshControl.endRefreshing()
            showFallbackOverlay(isServerError: false)
        }
    }

    @objc private func handleRetry() {
        loadURL(webView.url ?? Route.home)
    }

    // MARK: - UITabBarDelegate

    func tabBar(_ tabBar: UITabBar, didSelect item: UITabBarItem) {
        let target: URL
        switch item.tag {
        case 0: target = Route.home
        case 1: target = Route.jobs
        case 2: target = Route.categories
        case 3: target = Route.resume
        case 4:
            if let saved = UserDefaults.standard.string(forKey: Route.accountUrlKey),
               let url = URL(string: saved) {
                target = url
            } else {
                target = Route.userDashboard
            }
        default: target = Route.home
        }
        loadURL(target)
    }

    // MARK: - WKNavigationDelegate

    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        hasMainFrameError = false
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        refreshControl.endRefreshing()
        if let path = webView.url?.path.lowercased() {
            if path.contains("logout") || path.contains("delete_account") || path.contains("delete-account") {
                UserDefaults.standard.removeObject(forKey: Route.savedSessionKey)
                UserDefaults.standard.set(Route.userDashboard.absoluteString, forKey: Route.accountUrlKey)
            } else if path.hasPrefix("/company/") && !path.contains("login") && !path.contains("register") {
                UserDefaults.standard.set(Route.companyDashboard.absoluteString, forKey: Route.accountUrlKey)
            } else if path.hasPrefix("/user/") {
                UserDefaults.standard.set(Route.userDashboard.absoluteString, forKey: Route.accountUrlKey)
            }
        }
        webView.configuration.websiteDataStore.httpCookieStore.getAllCookies { cookies in
            if let ci = cookies.first(where: { $0.name == "ci_session" && $0.domain.contains("herjobs.in") }) {
                UserDefaults.standard.set(ci.value, forKey: Route.savedSessionKey)
            }
        }
        if !hasMainFrameError {
            let checkJS = """
            (function() {
                var txt = document.body ? document.body.innerText : '';
                return txt.indexOf('Unable to connect to the database') !== -1 ||
                       txt.indexOf('A PHP Error was encountered') !== -1;
            })();
            """
            webView.evaluateJavaScript(checkJS) { [weak self] result, _ in
                guard let self = self else { return }
                if let isServerErr = result as? Bool, isServerErr {
                    self.showFallbackOverlay(isServerError: true)
                } else {
                    self.offlineOverlay.isHidden = true
                }
            }
        }
        dismissSplashOverlay()
    }

    private func showFallbackOverlay(isServerError: Bool) {
        if isServerError {
            offlineTitleLabel.text = "Temporarily Refreshing"
            offlineSubtitleLabel.text = "HerJobs is reconnecting to the server. Please tap Try Again in a moment."
        } else {
            offlineTitleLabel.text = "No Internet Connection"
            offlineSubtitleLabel.text = "Please check your Wi-Fi or mobile data connection and try again."
        }
        offlineOverlay.isHidden = false
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        handleLoadError(error)
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        handleLoadError(error)
    }

    private func handleLoadError(_ error: Error) {
        let nsError = error as NSError
        if nsError.code == NSURLErrorCancelled { return }
        hasMainFrameError = true
        refreshControl.endRefreshing()
        showFallbackOverlay(isServerError: false)
        dismissSplashOverlay()
    }

    func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationAction: WKNavigationAction,
        decisionHandler: @escaping (WKNavigationActionPolicy) -> Void
    ) {
        guard let url = navigationAction.request.url else {
            decisionHandler(.allow)
            return
        }

        let scheme = url.scheme?.lowercased() ?? ""
        let host = url.host?.lowercased() ?? ""

        if (scheme == "https" || scheme == "http") && Route.internalHosts.contains(host) {
            let path = url.path.lowercased()
            let blockedPrefixes = [
                "/pricing",
                "/company",
                "/recruiter",
                "/herjobs/recruiter",
                "/employer",
                "/register/employeer",
                "/register/register_employeer",
                "/otp/recruiter",
                "/payment",
                "/checkout",
                "/razorpay"
            ]
            if blockedPrefixes.contains(where: { path == $0 || path.hasPrefix($0 + "/") || path.hasPrefix($0) }) {
                decisionHandler(.cancel)
                if navigationAction.targetFrame?.isMainFrame == true {
                    loadURL(URL(string: "https://herjobs.in/login")!)
                }
                return
            }
            decisionHandler(.allow)
            return
        }

        if scheme == "https" || scheme == "http" {
            let safari = SFSafariViewController(url: url)
            safari.preferredControlTintColor = brandPink
            present(safari, animated: true)
            decisionHandler(.cancel)
            return
        }

        if UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        }
        decisionHandler(.cancel)
    }

    // MARK: - WKUIDelegate

    func webView(
        _ webView: WKWebView,
        createWebViewWith configuration: WKWebViewConfiguration,
        for navigationAction: WKNavigationAction,
        windowFeatures: WKWindowFeatures
    ) -> WKWebView? {
        guard let url = navigationAction.request.url else { return nil }
        let host = url.host?.lowercased() ?? ""
        if Route.internalHosts.contains(host) {
            webView.load(URLRequest(url: url))
        } else if url.scheme == "https" || url.scheme == "http" {
            let safari = SFSafariViewController(url: url)
            safari.preferredControlTintColor = brandPink
            present(safari, animated: true)
        } else if UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        }
        return nil
    }

    func webView(
        _ webView: WKWebView,
        runJavaScriptAlertPanelWithMessage message: String,
        initiatedByFrame frame: WKFrameInfo,
        completionHandler: @escaping () -> Void
    ) {
        let alert = UIAlertController(title: "HerJobs", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler() })
        present(alert, animated: true)
    }

    func webView(
        _ webView: WKWebView,
        runJavaScriptConfirmPanelWithMessage message: String,
        initiatedByFrame frame: WKFrameInfo,
        completionHandler: @escaping (Bool) -> Void
    ) {
        let alert = UIAlertController(title: "HerJobs", message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in completionHandler(false) })
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in completionHandler(true) })
        present(alert, animated: true)
    }
}

