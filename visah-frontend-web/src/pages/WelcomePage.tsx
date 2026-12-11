import { useState } from 'react';
import { Icon } from '../components/Icon';

export function WelcomePage({ onStart }: { onStart: () => void }) {
  const [leaving, setLeaving] = useState(false);

  const start = () => {
    if (leaving) return;
    setLeaving(true);
    window.setTimeout(onStart, 240);
  };

  return (
    <section className={`welcome-page${leaving ? ' is-leaving' : ''}`}>
      <div className="welcome-cover">
        <div className="welcome-cover__top" aria-hidden="true">
          <div className="welcome-cover__disc">
            <span className="welcome-cover__disc-label" />
          </div>
        </div>
        <div className="welcome-cover__track-panel">
          <img className="welcome-cover__brand-logo" src="/Logo.svg" alt="ViSah" />
          <span className="welcome-cover__slogan">Visando experiências</span>
          <button
            className="welcome-page__start"
            type="button"
            onClick={start}
            disabled={leaving}
          >
            <span>{leaving ? 'Abrindo…' : 'Iniciar'}</span>
            <Icon name="arrow_forward" />
          </button>
        </div>
      </div>
    </section>
  );
}
