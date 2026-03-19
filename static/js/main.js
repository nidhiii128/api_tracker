// ── Admin tab switching ──────────────────────────────────────────────
function switchTab(event, tabId) {
  event.preventDefault();
  document.querySelectorAll('.tab-pane').forEach(p => p.style.display = 'none');
  document.querySelectorAll('.tab-link').forEach(l => l.classList.remove('active'));
  const pane = document.getElementById(tabId);
  if (pane) pane.style.display = 'block';
  event.currentTarget.classList.add('active');
}

// ── Hash-based tab on admin page load ──────────────────────────────
document.addEventListener('DOMContentLoaded', () => {
  const hash = window.location.hash.replace('#', '');
  if (hash && document.getElementById(hash)) {
    document.querySelectorAll('.tab-pane').forEach(p => p.style.display = 'none');
    document.querySelectorAll('.tab-link').forEach(l => l.classList.remove('active'));
    document.getElementById(hash).style.display = 'block';
    const link = document.querySelector(`.tab-link[href="#${hash}"]`);
    if (link) link.classList.add('active');
  }

  // ── API Key Lookup ───────────────────────────────────────────────
  const lookupBtn = document.getElementById('lookup-key-btn');
  if (lookupBtn) {
    lookupBtn.addEventListener('click', async () => {
      const keyId = document.getElementById('key_id_input').value;
      const infoBox = document.getElementById('key-info');
      if (!keyId) {
        infoBox.style.display = 'block';
        infoBox.innerHTML = '<span style="color:var(--accent-red)">Please enter a Key ID first.</span>';
        return;
      }
      try {
        const res = await fetch('/api/keys');
        const keys = await res.json();
        const key = keys.find(k => k.key_id == keyId);
        if (key) {
          const color = key.status === 'active' ? 'var(--accent-green)' : 'var(--accent-red)';
          infoBox.style.display = 'block';
          infoBox.innerHTML = `
            <span style="color:var(--text-muted)">Client:</span> <strong>${key.name}</strong> &nbsp;
            <span style="color:var(--text-muted)">Status:</span>
            <span style="color:${color}; font-weight:700;">${key.status}</span>
          `;
        } else {
          infoBox.style.display = 'block';
          infoBox.innerHTML = '<span style="color:var(--accent-red)">Key ID not found.</span>';
        }
      } catch (e) {
        infoBox.style.display = 'block';
        infoBox.innerHTML = '<span style="color:var(--accent-yellow)">Could not look up key.</span>';
      }
    });
  }
});
