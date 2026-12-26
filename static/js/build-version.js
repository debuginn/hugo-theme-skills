(() => {
  const groups = Array.from(document.querySelectorAll('[data-build-version]'));
  if (!groups.length) return;
  const close = group => {
    group.querySelector('button').setAttribute('aria-expanded', 'false');
    group.setAttribute('data-dismissed', '');
  };
  for (const group of groups) {
    const button = group.querySelector('button');
    const reset = () => group.removeAttribute('data-dismissed');
    group.addEventListener('pointerenter', reset);
    button.addEventListener('focus', reset);
    button.addEventListener('click', () => {
      if (button.getAttribute('aria-expanded') === 'true') return close(group);
      groups.filter(other => other !== group).forEach(close);
      reset();
      button.setAttribute('aria-expanded', 'true');
    });
  }
  document.addEventListener('pointerdown', event => {
    for (const group of groups) if (!group.contains(event.target)) close(group);
  });
  document.addEventListener('keydown', event => {
    if (event.key === 'Escape') groups.forEach(close);
  });
})();
