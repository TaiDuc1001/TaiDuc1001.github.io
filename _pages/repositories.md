---
layout: page
permalink: /repositories/
title: Repositories
description: A list of repositories I have created or contributed to.
nav: true
nav_order: 4

---

<!-- This file is used by bin/generate_repositories_page.rb to generate repositories.md. -->

## GitHub Users

<div class="repositories d-flex flex-wrap flex-md-row flex-column justify-content-between align-items-center">
  {% include repository/repo_user.liquid username='aita-lab' %}
  {% include repository/repo_user.liquid username='TaiDuc1001' %}
  {% include repository/repo_user.liquid username='Lamn17' %}
  {% include repository/repo_user.liquid username='nhut-ngnn' %}
  {% include repository/repo_user.liquid username='Purin1410' %}
</div>

---

<div class="github-repos-header d-flex flex-wrap justify-content-between align-items-center mb-3">
  <h2 class="mb-0">GitHub Repositories</h2>
  <div class="github-repos-filter-wrap d-flex align-items-center">
    <label for="github-repos-filter" class="mb-0">User:</label>
    <select id="github-repos-filter" class="github-repos-select" aria-label="Filter repositories by GitHub user"></select>
  </div>
</div>

<div id="github-repos-grid" class="repositories d-flex flex-wrap flex-md-row flex-column justify-content-between align-items-center">
  {% include repository/repo.liquid repository='aita-lab/FDAL' %}
  {% include repository/repo.liquid repository='TaiDuc1001/BandConformer' %}
  {% include repository/repo.liquid repository='TaiDuc1001/R3-CEC' %}
  {% include repository/repo.liquid repository='TaiDuc1001/CorrTie' %}
  {% include repository/repo.liquid repository='TaiDuc1001/DAAL' %}
  {% include repository/repo.liquid repository='Lamn17/RA-CEC' %}
  {% include repository/repo.liquid repository='Purin1410/PSRB' %}
  {% include repository/repo.liquid repository='Lamn17/DVAL' %}
  {% include repository/repo.liquid repository='nhut-ngnn/AURORA' %}
  {% include repository/repo.liquid repository='nhut-ngnn/GloMER' %}
  {% include repository/repo.liquid repository='nhut-ngnn/CemoBAM' %}
</div>

<nav id="github-repos-pagination" aria-label="GitHub repositories pagination" class="mt-4 d-flex justify-content-center"></nav>

<style>
  .github-repos-header {
    gap: 0.75rem;
  }
  .github-repos-filter-wrap {
    gap: 0.5rem;
    font-size: 0.9rem;
    color: var(--global-text-color-light);
  }
  .github-repos-select {
    background-color: var(--global-card-bg-color);
    color: var(--global-text-color);
    border: 1px solid var(--global-divider-color);
    border-radius: 6px;
    padding: 0.35rem 0.75rem;
    font-size: 0.875rem;
    cursor: pointer;
    outline: none;
  }
  .github-repos-select:focus,
  .github-repos-select:hover {
    border-color: var(--global-theme-color);
  }
  #github-repos-pagination .page-link {
    color: var(--global-text-color);
    background-color: var(--global-card-bg-color);
    border-color: var(--global-divider-color);
    cursor: pointer;
  }
  #github-repos-pagination .page-item.active .page-link {
    background-color: var(--global-theme-color);
    border-color: var(--global-theme-color);
    color: #fff;
  }
  #github-repos-pagination .page-item.disabled .page-link {
    opacity: 0.45;
    cursor: not-allowed;
  }
</style>

<script>
  document.addEventListener('DOMContentLoaded', function () {
    const grid = document.getElementById('github-repos-grid');
    const filterSelect = document.getElementById('github-repos-filter');
    const nav = document.getElementById('github-repos-pagination');
    if (!grid || !nav) return;

    const allItems = Array.from(grid.querySelectorAll(':scope > .repo--repo'));
    const perPage = 6;
    let activeOwner = 'all';
    let currentPage = 1;

    function getFilteredItems() {
      if (activeOwner === 'all') return allItems;
      return allItems.filter(function (item) {
        return (item.getAttribute('data-owner') || '').toLowerCase() === activeOwner;
      });
    }

    function initFilterSelect() {
      if (!filterSelect) return;

      const ownerCounts = new Map();
      const ownerLabels = new Map();

      document.querySelectorAll('.repo--user [data-github-user]').forEach(function (el) {
        const raw = el.getAttribute('data-github-user') || '';
        const key = raw.toLowerCase();
        if (key && !ownerLabels.has(key)) {
          ownerLabels.set(key, raw);
          ownerCounts.set(key, 0);
        }
      });

      allItems.forEach(function (item) {
        const ownerNameEl = item.querySelector('.repo-card__owner-name');
        const raw = (ownerNameEl ? ownerNameEl.textContent : item.getAttribute('data-owner') || '').trim();
        const key = (item.getAttribute('data-owner') || raw).toLowerCase();
        if (!key) return;
        if (!ownerLabels.has(key)) ownerLabels.set(key, raw);
        ownerCounts.set(key, (ownerCounts.get(key) || 0) + 1);
      });

      filterSelect.innerHTML = '';

      function addOption(key, label) {
        const opt = document.createElement('option');
        opt.value = key;
        opt.textContent = label;
        filterSelect.appendChild(opt);
      }

      addOption('all', 'All users');
      ownerCounts.forEach(function (count, key) {
        if (count > 0) {
          addOption(key, '@' + ownerLabels.get(key));
        }
      });

      filterSelect.value = activeOwner;
      filterSelect.addEventListener('change', function () {
        activeOwner = filterSelect.value || 'all';
        renderPage(1, false);
      });
    }

    function renderPage(page, shouldScroll) {
      const filtered = getFilteredItems();
      const totalPages = Math.max(1, Math.ceil(filtered.length / perPage));
      currentPage = Math.max(1, Math.min(page, totalPages));
      const start = (currentPage - 1) * perPage;
      const end = start + perPage;
      const visibleSet = new Set(filtered.slice(start, end));

      allItems.forEach(function (item) {
        item.style.display = visibleSet.has(item) ? '' : 'none';
      });

      if (totalPages <= 1) {
        nav.style.display = 'none';
        nav.innerHTML = '';
      } else {
        nav.style.display = '';
        const ul = document.createElement('ul');
        ul.className = 'pagination';

        function addButton(label, targetPage, disabled, active) {
          const li = document.createElement('li');
          li.className = 'page-item' + (disabled ? ' disabled' : '') + (active ? ' active' : '');
          const a = document.createElement('a');
          a.className = 'page-link';
          a.textContent = label;
          a.href = '#github-repos-grid';
          a.addEventListener('click', function (e) {
            e.preventDefault();
            if (!disabled && !active) {
              renderPage(targetPage, true);
            }
          });
          li.appendChild(a);
          ul.appendChild(li);
        }

        addButton('Previous', currentPage - 1, currentPage === 1, false);
        for (let p = 1; p <= totalPages; p++) {
          addButton(String(p), p, false, p === currentPage);
        }
        addButton('Next', currentPage + 1, currentPage === totalPages, false);

        nav.innerHTML = '';
        nav.appendChild(ul);
      }

      if (shouldScroll) {
        grid.scrollIntoView({ behavior: 'smooth', block: 'start' });
      }
    }

    initFilterSelect();
    renderPage(1, false);
  });
</script>
