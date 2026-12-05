package `in`.herjobs.app

import android.annotation.SuppressLint
import android.app.Activity
import android.app.DownloadManager
import android.content.ComponentCallbacks2
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Typeface
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Environment
import android.os.Message
import android.view.View
import android.view.ViewGroup
import android.webkit.CookieManager
import android.webkit.URLUtil
import android.webkit.ValueCallback
import android.webkit.WebChromeClient
import android.webkit.WebResourceError
import android.webkit.WebResourceRequest
import android.webkit.WebSettings
import android.webkit.WebView
import android.webkit.WebViewClient
import android.widget.FrameLayout
import android.widget.ImageView
import android.widget.TextView
import android.widget.Toast
import androidx.activity.OnBackPressedCallback
import androidx.activity.enableEdgeToEdge
import androidx.activity.result.contract.ActivityResultContracts
import androidx.appcompat.app.AppCompatActivity
import androidx.browser.customtabs.CustomTabColorSchemeParams
import androidx.browser.customtabs.CustomTabsIntent
import androidx.core.content.ContextCompat
import androidx.core.splashscreen.SplashScreen.Companion.installSplashScreen
import androidx.core.view.ViewCompat
import androidx.core.view.WindowInsetsCompat
import androidx.core.view.WindowInsetsControllerCompat
import `in`.herjobs.app.databinding.ActivityMainBinding

class MainActivity : AppCompatActivity() {

    companion object {
        private const val BASE_URL = "https://herjobs.in/"
        private const val URL_JOBS = "https://herjobs.in/jobs"
        private const val URL_CATEGORIES = "https://herjobs.in/categories"
        private const val URL_RESUME = "https://herjobs.in/user/resume"
        private const val URL_USER_DASHBOARD = "https://herjobs.in/user/dashboard"
        private const val URL_COMPANY_DASHBOARD = "https://herjobs.in/company/dashboard"
        private const val PREFS_NAME = "herjobs_session_prefs"
        private const val KEY_SAVED_COOKIES = "saved_cookies"
        private const val KEY_ACCOUNT_URL = "account_dashboard_url"
        private val TAB_URLS = listOf(BASE_URL, URL_JOBS, URL_CATEGORIES, URL_RESUME, URL_USER_DASHBOARD)
        private val INTERNAL_HOSTS = setOf("herjobs.in", "www.herjobs.in")

        private const val PERF_BOOST_JS = """
            (function() {
                if (!document.getElementById('herjobs-perf-style')) {
                    var s = document.createElement('style');
                    s.id = 'herjobs-perf-style';
                    s.textContent = `
                        html, body, * {
                            scroll-behavior: auto !important;
                        }
                        body {
                            -webkit-overflow-scrolling: touch;
                            text-rendering: optimizeSpeed;
                        }
                        img {
                            content-visibility: auto;
                        }
                        .animate__animated, .wow {
                            animation: none !important;
                            transition: none !important;
                        }
                    `;
                    (document.head || document.documentElement).appendChild(s);
                }
                var imgs = document.getElementsByTagName('img');
                for (var i = 6; i < imgs.length; i++) {
                    if (!imgs[i].hasAttribute('loading')) {
                        imgs[i].setAttribute('loading', 'lazy');
                    }
                    if (!imgs[i].hasAttribute('decoding')) {
                        imgs[i].setAttribute('decoding', 'async');
                    }
                }
            })();
        """

        private const val FOOTER_CLEANUP_JS = """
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
        """

        private const val CATEGORIES_STYLE_JS = """
            (function() {
                if (location.pathname.toLowerCase().indexOf('/categories') !== 0) return;
                if (document.getElementById('herjobs-cat-style')) return;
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
                        box-shadow: 0 4px 14px rgba(237, 45, 123, 0.06) !important;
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
                    }
                    .hj-cat-card {
                        background: #FFFFFF !important;
                        border: 1px solid #EFE2EA !important;
                        border-radius: 16px !important;
                        margin-bottom: 11px !important;
                        padding: 0 !important;
                        overflow: hidden !important;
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
                        margin: 10px 0 !important;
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
            })();
        """

        private const val CATEGORIES_DOM_JS = """
            (function() {
                if (location.pathname.toLowerCase().indexOf('/categories') !== 0) return;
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
                        '<div class="hj-cat-icon"></div>' +
                        '<div class="hj-cat-meta">' +
                            '<div class="hj-cat-title"></div>' +
                            '<div class="hj-cat-roles-count">' + roleCols.length + ' specializations</div>' +
                        '</div>' +
                        '<span class="hj-cat-badge ' + (jobCount > 0 ? 'has-jobs' : 'no-jobs') + '">' +
                            (jobCount > 0 ? (jobCount + (jobCount === 1 ? ' Job' : ' Jobs')) : '0 Jobs') +
                        '</span>' +
                        '<span class="hj-cat-chevron">&#9662;</span>';
                    header.querySelector('.hj-cat-icon').textContent = initials;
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

                    card.textContent = '';
                    card.appendChild(header);
                    card.appendChild(body);

                    if (jobCount > 0 && !openedFirstActive) {
                        card.classList.add('open');
                        openedFirstActive = true;
                    }
                });

                listCol.addEventListener('click', function(e) {
                    var header = e.target.closest ? e.target.closest('.hj-cat-header') : null;
                    if (!header) return;
                    var card = header.parentElement;
                    if (card && card.classList.contains('hj-cat-card')) {
                        card.classList.toggle('open');
                    }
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
        """
    }

    private lateinit var binding: ActivityMainBinding
    private val tabWebViews = arrayOfNulls<WebView>(5)
    private val tabAuthEpoch = IntArray(5) { -1 }
    private val tabErrorState = BooleanArray(5) { false }
    private var currentAuthEpoch: Int = 0
    private var filePathCallback: ValueCallback<Array<Uri>>? = null
    private var lastBackPressedMs: Long = 0L
    private var currentTabIndex: Int = 0
    private var initialPageLoaded = false

    private val fileChooserLauncher = registerForActivityResult(
        ActivityResultContracts.StartActivityForResult()
    ) { result ->
        val callback = filePathCallback ?: return@registerForActivityResult
        filePathCallback = null

        if (result.resultCode != Activity.RESULT_OK || result.data == null) {
            callback.onReceiveValue(null)
            return@registerForActivityResult
        }

        val data = result.data
        val uris = mutableListOf<Uri>()
        data?.clipData?.let { clip ->
            for (i in 0 until clip.itemCount) {
                clip.getItemAt(i).uri?.let { uris.add(it) }
            }
        }
        if (uris.isEmpty()) {
            data?.data?.let { uris.add(it) }
        }
        callback.onReceiveValue(if (uris.isEmpty()) null else uris.toTypedArray())
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        installSplashScreen()
        enableEdgeToEdge()
        super.onCreate(savedInstanceState)

        binding = ActivityMainBinding.inflate(layoutInflater)
        setContentView(binding.root)

        WindowInsetsControllerCompat(window, window.decorView).isAppearanceLightStatusBars = true
        CookieManager.getInstance().setAcceptCookie(true)
        restorePersistedCookiesIfNeeded()

        applyWindowInsets()
        setupBottomNav()
        setupSwipeRefresh()
        setupOfflineRetry()
        setupBackNavigation()

        // Fast fallback so splash never blocks initial render
        binding.splashOverlay.postDelayed({ dismissSplashOverlay() }, 1600L)

        val launchUrl = extractLaunchUrl(intent)
        val startTab = launchUrl?.let { resolveTabIndex(it) } ?: 0
        val defaultUrl = if (startTab == 4) getSavedAccountUrl() else TAB_URLS[startTab]
        switchToTab(startTab, launchUrl ?: defaultUrl)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        extractLaunchUrl(intent)?.let { url ->
            val targetTab = resolveTabIndex(url) ?: currentTabIndex
            switchToTab(targetTab, url)
        }
    }

    override fun onPause() {
        super.onPause()
        persistCookies()
    }

    override fun onStop() {
        super.onStop()
        persistCookies()
    }

    override fun onTrimMemory(level: Int) {
        super.onTrimMemory(level)
        if (level >= ComponentCallbacks2.TRIM_MEMORY_RUNNING_LOW) {
            for (i in tabWebViews.indices) {
                if (i != currentTabIndex) {
                    tabWebViews[i]?.let { wv ->
                        binding.webViewContainer.removeView(wv)
                        wv.stopLoading()
                        wv.destroy()
                        tabWebViews[i] = null
                        tabAuthEpoch[i] = -1
                    }
                }
            }
        }
    }

    override fun onDestroy() {
        for (i in tabWebViews.indices) {
            tabWebViews[i]?.apply {
                stopLoading()
                destroy()
            }
            tabWebViews[i] = null
        }
        super.onDestroy()
    }

    private fun activeWebView(): WebView? = tabWebViews[currentTabIndex]

    private fun applyWindowInsets() {
        ViewCompat.setOnApplyWindowInsetsListener(binding.rootContainer) { view, insets ->
            val sysBars = insets.getInsets(WindowInsetsCompat.Type.systemBars())
            val imeInsets = insets.getInsets(WindowInsetsCompat.Type.ime())
            val imeVisible = insets.isVisible(WindowInsetsCompat.Type.ime())

            view.setPadding(
                sysBars.left,
                sysBars.top,
                sysBars.right,
                maxOf(sysBars.bottom, imeInsets.bottom)
            )
            binding.bottomNavContainer.visibility = if (imeVisible) View.GONE else View.VISIBLE
            insets
        }
    }

    @SuppressLint("SetJavaScriptEnabled")
    private fun createConfiguredWebView(tabIndex: Int): WebView {
        val webView = WebView(this).apply {
            layoutParams = FrameLayout.LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.MATCH_PARENT
            )
            overScrollMode = View.OVER_SCROLL_NEVER
            setLayerType(View.LAYER_TYPE_HARDWARE, null)
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            webView.setRendererPriorityPolicy(WebView.RENDERER_PRIORITY_IMPORTANT, true)
            webView.importantForAutofill = View.IMPORTANT_FOR_AUTOFILL_YES
        }

        CookieManager.getInstance().setAcceptThirdPartyCookies(webView, true)

        webView.settings.apply {
            javaScriptEnabled = true
            domStorageEnabled = true
            javaScriptCanOpenWindowsAutomatically = true
            setSupportMultipleWindows(true)
            allowFileAccess = true
            allowContentAccess = true
            loadWithOverviewMode = true
            useWideViewPort = true
            builtInZoomControls = false
            displayZoomControls = false
            cacheMode = WebSettings.LOAD_DEFAULT
            mixedContentMode = WebSettings.MIXED_CONTENT_NEVER_ALLOW
            mediaPlaybackRequiresUserGesture = false
            userAgentString = "$userAgentString HerJobsApp/1.0"
        }

        webView.setDownloadListener { url, userAgent, contentDisposition, mimeType, _ ->
            enqueueDownload(url, userAgent, contentDisposition, mimeType)
        }

        webView.webViewClient = object : WebViewClient() {
            override fun shouldOverrideUrlLoading(
                view: WebView?,
                request: WebResourceRequest?
            ): Boolean {
                val uri = request?.url ?: return false
                return handleUriNavigation(uri)
            }

            override fun onPageStarted(view: WebView?, url: String?, favicon: Bitmap?) {
                super.onPageStarted(view, url, favicon)
                tabErrorState[tabIndex] = false
                if (tabIndex == currentTabIndex) {
                    binding.progressBar.visibility = View.VISIBLE
                    url?.let { syncBottomNavWithUrl(it) }
                }
            }

            override fun onPageCommitVisible(view: WebView?, url: String?) {
                super.onPageCommitVisible(view, url)
                view?.evaluateJavascript(PERF_BOOST_JS, null)
                view?.evaluateJavascript(FOOTER_CLEANUP_JS, null)
                view?.evaluateJavascript(CATEGORIES_STYLE_JS, null)
                if (tabIndex == currentTabIndex) {
                    dismissSplashOverlay()
                }
            }

            override fun onPageFinished(view: WebView?, url: String?) {
                super.onPageFinished(view, url)
                view?.evaluateJavascript(PERF_BOOST_JS, null)
                view?.evaluateJavascript(FOOTER_CLEANUP_JS, null)
                view?.evaluateJavascript(CATEGORIES_STYLE_JS, null)
                view?.evaluateJavascript(CATEGORIES_DOM_JS, null)
                url?.let { handleAuthNavigation(it, tabIndex) }
                persistCookies()
                if (tabIndex == currentTabIndex) {
                    binding.swipeRefresh.isRefreshing = false
                    binding.progressBar.visibility = View.GONE
                    if (!tabErrorState[tabIndex]) {
                        checkServerErrorPage(view)
                    }
                    dismissSplashOverlay()
                    url?.let { syncBottomNavWithUrl(it) }
                }
            }

            override fun onReceivedError(
                view: WebView?,
                request: WebResourceRequest?,
                error: WebResourceError?
            ) {
                super.onReceivedError(view, request, error)
                if (request?.isForMainFrame == true) {
                    tabErrorState[tabIndex] = true
                    if (tabIndex == currentTabIndex) {
                        binding.swipeRefresh.isRefreshing = false
                        binding.progressBar.visibility = View.GONE
                        showFallbackState(isServerError = false)
                        dismissSplashOverlay()
                    }
                }
            }
        }

        webView.webChromeClient = object : WebChromeClient() {
            override fun onProgressChanged(view: WebView?, newProgress: Int) {
                super.onProgressChanged(view, newProgress)
                if (tabIndex != currentTabIndex) return
                binding.progressBar.progress = newProgress
                if (newProgress >= 45) {
                    dismissSplashOverlay()
                }
                if (newProgress >= 95) {
                    binding.progressBar.visibility = View.GONE
                }
            }

            override fun onShowFileChooser(
                wv: WebView?,
                callback: ValueCallback<Array<Uri>>?,
                params: FileChooserParams?
            ): Boolean {
                filePathCallback?.onReceiveValue(null)
                filePathCallback = callback

                val intent = params?.createIntent() ?: Intent(Intent.ACTION_GET_CONTENT).apply {
                    addCategory(Intent.CATEGORY_OPENABLE)
                    type = "*/*"
                }
                if (params?.mode == FileChooserParams.MODE_OPEN_MULTIPLE) {
                    intent.putExtra(Intent.EXTRA_ALLOW_MULTIPLE, true)
                }
                return try {
                    fileChooserLauncher.launch(intent)
                    true
                } catch (_: Exception) {
                    filePathCallback?.onReceiveValue(null)
                    filePathCallback = null
                    false
                }
            }

            override fun onCreateWindow(
                view: WebView?,
                isDialog: Boolean,
                isUserGesture: Boolean,
                resultMsg: Message?
            ): Boolean {
                val href = view?.hitTestResult?.extra
                if (!href.isNullOrBlank()) {
                    val uri = Uri.parse(href)
                    if (!handleUriNavigation(uri)) {
                        activeWebView()?.loadUrl(href)
                    }
                    return false
                }
                val transport = resultMsg?.obj as? WebView.WebViewTransport ?: return false
                val tempWebView = WebView(this@MainActivity)
                tempWebView.webViewClient = object : WebViewClient() {
                    override fun shouldOverrideUrlLoading(
                        v: WebView?,
                        req: WebResourceRequest?
                    ): Boolean {
                        req?.url?.let { target ->
                            if (!handleUriNavigation(target)) {
                                activeWebView()?.loadUrl(target.toString())
                            }
                        }
                        tempWebView.destroy()
                        return true
                    }
                }
                transport.webView = tempWebView
                resultMsg.sendToTarget()
                return true
            }
        }

        return webView
    }

    private fun switchToTab(tabIndex: Int, explicitUrl: String? = null) {
        selectTab(tabIndex)

        for (i in tabWebViews.indices) {
            tabWebViews[i]?.visibility = if (i == tabIndex) View.VISIBLE else View.GONE
        }

        val defaultTabUrl = if (tabIndex == 4) getSavedAccountUrl() else TAB_URLS[tabIndex]
        var wv = tabWebViews[tabIndex]
        if (wv == null) {
            wv = createConfiguredWebView(tabIndex)
            tabWebViews[tabIndex] = wv
            binding.webViewContainer.addView(wv)
            loadUrlOrOffline(wv, explicitUrl ?: defaultTabUrl, tabIndex)
            return
        }

        wv.visibility = View.VISIBLE
        if (explicitUrl != null) {
            loadUrlOrOffline(wv, explicitUrl, tabIndex)
            return
        }

        if (tabErrorState[tabIndex]) {
            loadUrlOrOffline(wv, wv.url ?: defaultTabUrl, tabIndex)
            return
        }

        val authSensitive = (tabIndex == 3 || tabIndex == 4 || tabIndex == 0)
        if (authSensitive && tabAuthEpoch[tabIndex] != currentAuthEpoch) {
            loadUrlOrOffline(wv, defaultTabUrl, tabIndex)
        } else {
            binding.offlineLayout.visibility = View.GONE
            binding.progressBar.visibility = View.GONE
            binding.swipeRefresh.isRefreshing = false
        }
    }

    private fun getSavedAccountUrl(): String {
        val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        return prefs.getString(KEY_ACCOUNT_URL, URL_USER_DASHBOARD) ?: URL_USER_DASHBOARD
    }

    private fun handleAuthNavigation(url: String, tabIndex: Int) {
        val path = Uri.parse(url).path?.lowercase() ?: return
        val prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

        when {
            path.contains("logout") -> {
                prefs.edit()
                    .remove(KEY_SAVED_COOKIES)
                    .putString(KEY_ACCOUNT_URL, URL_USER_DASHBOARD)
                    .apply()
                currentAuthEpoch++
                tabAuthEpoch[tabIndex] = currentAuthEpoch
            }
            path.startsWith("/company/") && !path.contains("login") && !path.contains("register") -> {
                val prev = prefs.getString(KEY_ACCOUNT_URL, URL_USER_DASHBOARD)
                if (prev != URL_COMPANY_DASHBOARD) {
                    prefs.edit().putString(KEY_ACCOUNT_URL, URL_COMPANY_DASHBOARD).apply()
                    currentAuthEpoch++
                } else if (tabAuthEpoch[tabIndex] == -1) {
                    currentAuthEpoch++
                }
                tabAuthEpoch[tabIndex] = currentAuthEpoch
            }
            path.startsWith("/user/") -> {
                val prev = prefs.getString(KEY_ACCOUNT_URL, URL_USER_DASHBOARD)
                if (prev != URL_USER_DASHBOARD) {
                    prefs.edit().putString(KEY_ACCOUNT_URL, URL_USER_DASHBOARD).apply()
                    currentAuthEpoch++
                } else if (tabAuthEpoch[tabIndex] == -1) {
                    currentAuthEpoch++
                }
                tabAuthEpoch[tabIndex] = currentAuthEpoch
            }
        }
    }

    private fun persistCookies() {
        val cm = CookieManager.getInstance()
        val cookies = cm.getCookie(BASE_URL)
        if (!cookies.isNullOrBlank() && cookies.contains("ci_session=")) {
            getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
                .edit()
                .putString(KEY_SAVED_COOKIES, cookies)
                .apply()
        }
        cm.flush()
    }

    private fun restorePersistedCookiesIfNeeded() {
        val cm = CookieManager.getInstance()
        val existing = cm.getCookie(BASE_URL)
        if (!existing.isNullOrBlank() && existing.contains("ci_session=")) return

        val saved = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            .getString(KEY_SAVED_COOKIES, null) ?: return
        saved.split(";").map { it.trim() }.filter { it.startsWith("ci_session=") }.forEach { pair ->
            val cookieStr = "$pair; Path=/; Max-Age=2592000; Secure; HttpOnly; SameSite=Lax"
            cm.setCookie("https://herjobs.in", cookieStr)
            cm.setCookie("https://www.herjobs.in", cookieStr)
        }
        cm.flush()
    }

    private fun handleUriNavigation(uri: Uri): Boolean {
        val scheme = uri.scheme?.lowercase() ?: return false
        val host = uri.host?.lowercase() ?: ""

        if ((scheme == "https" || scheme == "http") && INTERNAL_HOSTS.contains(host)) {
            return false
        }

        if (scheme == "https" || scheme == "http") {
            openCustomTab(uri)
            return true
        }

        return try {
            val intent = if (scheme == "intent") {
                Intent.parseUri(uri.toString(), Intent.URI_INTENT_SCHEME)
            } else {
                Intent(Intent.ACTION_VIEW, uri)
            }
            startActivity(intent)
            true
        } catch (_: Exception) {
            Toast.makeText(this, R.string.no_app_found, Toast.LENGTH_SHORT).show()
            true
        }
    }

    private fun openCustomTab(uri: Uri) {
        try {
            val colorParams = CustomTabColorSchemeParams.Builder()
                .setToolbarColor(ContextCompat.getColor(this, R.color.brand_surface))
                .build()
            val customTabsIntent = CustomTabsIntent.Builder()
                .setDefaultColorSchemeParams(colorParams)
                .setShowTitle(true)
                .build()
            customTabsIntent.launchUrl(this, uri)
        } catch (_: Exception) {
            try {
                startActivity(Intent(Intent.ACTION_VIEW, uri))
            } catch (_: Exception) {
                Toast.makeText(this, R.string.no_app_found, Toast.LENGTH_SHORT).show()
            }
        }
    }

    private fun enqueueDownload(
        url: String,
        userAgent: String,
        contentDisposition: String,
        mimeType: String
    ) {
        try {
            val request = DownloadManager.Request(Uri.parse(url)).apply {
                setMimeType(mimeType)
                val cookies = CookieManager.getInstance().getCookie(url)
                if (!cookies.isNullOrBlank()) {
                    addRequestHeader("Cookie", cookies)
                }
                addRequestHeader("User-Agent", userAgent)
                val fileName = URLUtil.guessFileName(url, contentDisposition, mimeType)
                setTitle(fileName)
                setDescription(getString(R.string.app_name))
                setNotificationVisibility(DownloadManager.Request.VISIBILITY_VISIBLE_NOTIFY_COMPLETED)
                setDestinationInExternalPublicDir(Environment.DIRECTORY_DOWNLOADS, fileName)
            }
            val dm = getSystemService(Context.DOWNLOAD_SERVICE) as DownloadManager
            dm.enqueue(request)
            val fileName = URLUtil.guessFileName(url, contentDisposition, mimeType)
            Toast.makeText(
                this,
                getString(R.string.downloading_file, fileName),
                Toast.LENGTH_SHORT
            ).show()
        } catch (_: Exception) {
            Toast.makeText(this, R.string.download_failed, Toast.LENGTH_SHORT).show()
        }
    }

    private fun setupBottomNav() {
        val tabViews = listOf(
            binding.tabHome,
            binding.tabJobs,
            binding.tabCategories,
            binding.tabResume,
            binding.tabAccount
        )

        tabViews.forEachIndexed { index, tabView ->
            tabView.setOnClickListener {
                if (currentTabIndex == index && binding.offlineLayout.visibility != View.VISIBLE) {
                    activeWebView()?.evaluateJavascript(
                        "window.scrollTo({top: 0, behavior: 'smooth'});",
                        null
                    )
                } else {
                    switchToTab(index)
                }
            }
        }
        selectTab(0)
    }

    private fun selectTab(selectedIndex: Int) {
        currentTabIndex = selectedIndex
        val activeColor = ContextCompat.getColor(this, R.color.brand_primary)
        val inactiveColor = ContextCompat.getColor(this, R.color.brand_muted)

        val tabs = listOf(
            Triple(binding.pillHome, binding.iconHome, binding.labelHome) to
                Pair(R.drawable.ic_nav_home_filled, R.drawable.ic_nav_home_outline),
            Triple(binding.pillJobs, binding.iconJobs, binding.labelJobs) to
                Pair(R.drawable.ic_nav_jobs_filled, R.drawable.ic_nav_jobs_outline),
            Triple(binding.pillCategories, binding.iconCategories, binding.labelCategories) to
                Pair(R.drawable.ic_nav_categories_filled, R.drawable.ic_nav_categories_outline),
            Triple(binding.pillResume, binding.iconResume, binding.labelResume) to
                Pair(R.drawable.ic_nav_resume_filled, R.drawable.ic_nav_resume_outline),
            Triple(binding.pillAccount, binding.iconAccount, binding.labelAccount) to
                Pair(R.drawable.ic_nav_account_filled, R.drawable.ic_nav_account_outline)
        )

        tabs.forEachIndexed { index, (views, icons) ->
            val (pill: FrameLayout, icon: ImageView, label: TextView) = views
            val (filledIcon, outlineIcon) = icons
            val isActive = index == selectedIndex

            if (isActive) {
                pill.setBackgroundResource(R.drawable.bg_nav_pill_active)
                icon.setImageResource(filledIcon)
                icon.setColorFilter(activeColor)
                label.setTextColor(activeColor)
                label.setTypeface(null, Typeface.BOLD)
            } else {
                pill.background = null
                icon.setImageResource(outlineIcon)
                icon.setColorFilter(inactiveColor)
                label.setTextColor(inactiveColor)
                label.setTypeface(null, Typeface.NORMAL)
            }
        }
    }

    private fun resolveTabIndex(url: String): Int? {
        val path = Uri.parse(url).path?.lowercase() ?: "/"
        return when {
            path == "/" || path.isBlank() -> 0
            path.startsWith("/jobs") -> 1
            path.startsWith("/categories") || path.startsWith("/job_locations") -> 2
            path.startsWith("/user/resume") -> 3
            path.startsWith("/login") || path.startsWith("/register") ||
                path.startsWith("/recruiter_login") || path.startsWith("/recruiter_register") ||
                path.startsWith("/user") || path.startsWith("/company") -> 4
            else -> null
        }
    }

    private fun syncBottomNavWithUrl(url: String) {
        val targetIndex = resolveTabIndex(url) ?: return
        if (currentTabIndex != targetIndex) {
            selectTab(targetIndex)
        }
    }

    private fun checkServerErrorPage(view: WebView?) {
        view?.evaluateJavascript(
            """
            (function() {
                var txt = document.body ? document.body.innerText : '';
                return txt.indexOf('Unable to connect to the database') !== -1 ||
                       txt.indexOf('A PHP Error was encountered') !== -1;
            })();
            """.trimIndent()
        ) { result ->
            if (result == "true") {
                tabErrorState[currentTabIndex] = true
                showFallbackState(isServerError = true)
            } else if (!tabErrorState[currentTabIndex]) {
                binding.offlineLayout.visibility = View.GONE
            }
        }
    }

    private fun showFallbackState(isServerError: Boolean) {
        if (isServerError) {
            binding.txtOfflineTitle.setText(R.string.server_error_title)
            binding.txtOfflineSubtitle.setText(R.string.server_error_subtitle)
        } else {
            binding.txtOfflineTitle.setText(R.string.offline_title)
            binding.txtOfflineSubtitle.setText(R.string.offline_subtitle)
        }
        binding.offlineLayout.visibility = View.VISIBLE
    }

    private fun setupSwipeRefresh() {
        binding.swipeRefresh.setColorSchemeColors(
            ContextCompat.getColor(this, R.color.brand_primary)
        )
        binding.swipeRefresh.setOnChildScrollUpCallback { _, _ ->
            (activeWebView()?.scrollY ?: 0) > 0
        }
        binding.swipeRefresh.setOnRefreshListener {
            val wv = activeWebView()
            if (isNetworkAvailable() && wv != null) {
                tabErrorState[currentTabIndex] = false
                binding.offlineLayout.visibility = View.GONE
                wv.reload()
            } else {
                binding.swipeRefresh.isRefreshing = false
                showFallbackState(isServerError = false)
            }
        }
    }

    private fun setupOfflineRetry() {
        binding.btnRetry.setOnClickListener {
            val wv = activeWebView()
            if (wv != null) {
                loadUrlOrOffline(wv, wv.url ?: TAB_URLS[currentTabIndex], currentTabIndex)
            } else {
                switchToTab(currentTabIndex, TAB_URLS[currentTabIndex])
            }
        }
    }

    private fun setupBackNavigation() {
        onBackPressedDispatcher.addCallback(this, object : OnBackPressedCallback(true) {
            override fun handleOnBackPressed() {
                val wv = activeWebView()
                if (wv != null && wv.canGoBack()) {
                    wv.goBack()
                    return
                }
                if (currentTabIndex != 0) {
                    switchToTab(0)
                    return
                }
                val now = System.currentTimeMillis()
                if (now - lastBackPressedMs < 2000L) {
                    finish()
                } else {
                    lastBackPressedMs = now
                    Toast.makeText(
                        this@MainActivity,
                        R.string.press_back_again,
                        Toast.LENGTH_SHORT
                    ).show()
                }
            }
        })
    }

    private fun loadUrlOrOffline(webView: WebView, url: String, tabIndex: Int) {
        if (isNetworkAvailable()) {
            tabErrorState[tabIndex] = false
            binding.offlineLayout.visibility = View.GONE
            tabAuthEpoch[tabIndex] = currentAuthEpoch
            webView.loadUrl(url)
        } else {
            dismissSplashOverlay()
            tabErrorState[tabIndex] = true
            showFallbackState(isServerError = false)
        }
    }

    private fun dismissSplashOverlay() {
        if (initialPageLoaded) return
        initialPageLoaded = true
        binding.splashOverlay.animate()
            .alpha(0f)
            .setDuration(150L)
            .withEndAction {
                binding.splashOverlay.visibility = View.GONE
            }
            .start()
    }

    private fun extractLaunchUrl(intent: Intent?): String? {
        val data = intent?.data ?: return null
        val host = data.host?.lowercase() ?: return null
        return if (data.scheme == "https" && INTERNAL_HOSTS.contains(host)) {
            data.toString()
        } else {
            null
        }
    }

    private fun isNetworkAvailable(): Boolean {
        val cm = getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
        val network = cm.activeNetwork ?: return false
        val caps = cm.getNetworkCapabilities(network) ?: return false
        return caps.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)
    }
}
