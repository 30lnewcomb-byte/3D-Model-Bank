'use client';

import { useMemo, useState } from 'react';

const demoModels = [];

export default function Home() {
  const [query, setQuery] = useState('');
  const filtered = useMemo(() => demoModels.filter((model) =>
    model.name.toLowerCase().includes(query.toLowerCase())
  ), [query]);

  return (
    <main className="shell">
      <header className="header">
        <div>
          <p className="subtle">PERSONAL 3D MODEL ARCHIVE</p>
          <h1 className="title">3D Model Bank</h1>
        </div>
        <div className="status">● Local agent — waiting to connect</div>
      </header>

      <section className="grid">
        <div className="card"><div className="subtle">Models</div><div className="stat">0</div></div>
        <div className="card"><div className="subtle">Cloud</div><div className="stat">0 B</div></div>
        <div className="card"><div className="subtle">Upload queue</div><div className="stat">0</div></div>
        <div className="card"><div className="subtle">Ori</div><div className="stat">Ready</div></div>
      </section>

      <section className="panel">
        <input className="search" value={query} onChange={(event) => setQuery(event.target.value)} placeholder="Search your models..." />
        <div className="card empty">
          {filtered.length === 0 ? 'Your model library will appear here once the local agent is connected.' : filtered.map((model) => <div key={model.name}>{model.name}</div>)}
        </div>
      </section>
    </main>
  );
}
