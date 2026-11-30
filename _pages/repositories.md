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

## GitHub Repositories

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
    const nav = document.getElementById('github-repos-pagination');
    if (!grid || !nav) return;

    const items = Array.from(grid.querySelectorAll(':scope > .repo--repo'));
    const perPage = 6;
    const totalPages = Math.ceil(items.length / perPage);

    if (totalPages <= 1) {
      nav.style.display = 'none';
      return;
    }

    let currentPage = 1;

    function renderPage(page, shouldScroll) {
      currentPage = Math.max(1, Math.min(page, totalPages));
      const start = (currentPage - 1) * perPage;
      const end = start + perPage;

      items.forEach(function (item, idx) {
        item.style.display = idx >= start && idx < end ? '' : 'none';
      });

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

      if (shouldScroll) {
        grid.scrollIntoView({ behavior: 'smooth', block: 'start' });
      }
    }

    renderPage(1, false);
  });
</script>
