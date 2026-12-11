import { useMemo, useState, type FormEvent } from 'react';
import { Icon } from '../components/Icon';
import type { Track } from '../types/catalog';

type SearchKind = 'album' | 'track';

type SearchPageProps = {
  query: string;
  results: Track[];
  busy: boolean;
  error: string;
  onQueryChange: (query: string) => void;
  onSearch: (query: string) => void;
  onSelectTrack: (track: Track) => void;
  onOpenAlbum: (track: Track) => void;
  onOpenArtists: () => void;
};

const categories: { id: SearchKind; label: string; icon: string; subtitle: string; details: string[] }[] = [
  { id: 'album', label: 'Álbum', icon: 'album', subtitle: 'CAPAS E LANÇAMENTOS', details: ['ARTISTA', 'FAIXAS', 'ANO'] },
  { id: 'track', label: 'Música', icon: 'music_note', subtitle: 'FAIXAS DO CATÁLOGO', details: ['TÍTULO', 'ÁLBUM', 'ARTISTA'] },
];

export function SearchPage({
  query,
  results,
  busy,
  error,
  onQueryChange,
  onSearch,
  onSelectTrack,
  onOpenAlbum,
  onOpenArtists,
}: SearchPageProps) {
  const [kind, setKind] = useState<SearchKind>('album');
  const [submittedQuery, setSubmittedQuery] = useState('');
  const normalizedQuery = submittedQuery.trim().toLocaleLowerCase('pt-BR');

  const visibleResults = useMemo(() => {
    if (!normalizedQuery) return [];
    const matches = results.filter((track) => {
      const value =
        kind === 'album'
          ? track.album
          : track.title;
      return value.toLocaleLowerCase('pt-BR').includes(normalizedQuery);
    });

    if (kind === 'track') return matches;
    const seen = new Set<string>();
    return matches.filter((track) => {
      const key = `${track.artistId}:${track.albumId ?? track.album}`;
      if (seen.has(key)) return false;
      seen.add(key);
      return true;
    });
  }, [kind, normalizedQuery, results]);
  const displayedResults = visibleResults.slice(0, 6);

  const submit = (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    setSubmittedQuery(query.trim());
    onSearch(query);
  };

  const chooseCategory = (next: SearchKind) => {
    setKind(next);
    if (submittedQuery) onSearch(submittedQuery);
  };

  const selectResult = (track: Track) => {
    if (kind === 'album') onOpenAlbum(track);
    else onSelectTrack(track);
  };

  return (
    <section className="search-page" aria-labelledby="search-title">
      <div className="search-page__intro">
        <h1 id="search-title">O que você quer encontrar?</h1>
        <p>Explore álbuns e músicas de todo o catálogo.</p>
      </div>

      <div className="search-page__layout">
        <aside className="search-sleeves" aria-label="Categorias de pesquisa">
          {categories.map((category) => (
            <button
              type="button"
              key={category.id}
              className={`search-sleeve search-sleeve--${category.id}${kind === category.id ? ' is-active' : ''}`}
              aria-pressed={kind === category.id}
              onClick={() => chooseCategory(category.id)}
            >
              <span className="search-sleeve__paper">
                <span className="search-sleeve__topline">VISAH · {category.subtitle}</span>
                <span className="search-sleeve__mark" aria-hidden="true">
                  <Icon name={category.icon} />
                </span>
                <strong>{category.label}</strong>
                <span className="search-sleeve__details">
                  {category.details.map((detail, index) => (
                    <span key={detail}><b>0{index + 1}</b>{detail}</span>
                  ))}
                </span>
              </span>
              <span className="search-sleeve__vinyl" aria-hidden="true">
                <span>{category.label}</span>
              </span>
            </button>
          ))}
        </aside>

        <div className="search-page__content">
          <div className="search-page__category-label">
            <span>BUSCAR POR</span>
            <strong>{categories.find((category) => category.id === kind)?.label}</strong>
          </div>
          <form className="search-page__form" onSubmit={submit}>
            <Icon name="search" />
            <input
              value={query}
              onChange={(event) => onQueryChange(event.target.value)}
              placeholder={`Digite o nome de ${kind === 'track' ? 'uma música' : 'um álbum'}`}
              aria-label={`Pesquisar ${kind === 'track' ? 'música' : 'álbum'}`}
            />
            <button type="submit" disabled={busy || !query.trim()}>
              {busy ? 'Buscando…' : 'Pesquisar'}
              {!busy && <Icon name="arrow_forward" />}
            </button>
          </form>

          <div className="search-page__results" aria-live="polite">
            {error && <p className="search-page__message is-error">{error}</p>}
            {!submittedQuery && (
              <div className="search-page__welcome">
                <span className="search-page__welcome-icon"><Icon name="graphic_eq" /></span>
                <strong>Escolha uma categoria e comece a explorar</strong>
                <p>Escolha um disco, digite o que procura e explore o catálogo completo.</p>
              </div>
            )}
            {submittedQuery && busy && (
              <p className="search-page__message">Procurando por “{submittedQuery}”…</p>
            )}
            {submittedQuery && !busy && visibleResults.length === 0 && !error && (
              <p className="search-page__message">Não encontramos {kind === 'track' ? 'músicas' : 'álbuns'} para “{submittedQuery}”.</p>
            )}
            {visibleResults.length > 0 && (
              <>
                <div className="search-page__results-heading">
                  <span>RESULTADOS</span>
                  <small>{visibleResults.length > displayedResults.length ? `Primeiros ${displayedResults.length}` : `${displayedResults.length} encontrados`}</small>
                </div>
                <div className="search-page__result-list">
                  {displayedResults.map((track) => (
                    <button type="button" className="search-page__result" key={track.id} onClick={() => selectResult(track)}>
                      <img src={track.coverUrl || track.image} alt="" />
                      <span className="search-page__result-copy">
                        <strong>{kind === 'album' ? track.album : track.title}</strong>
                        <small>{kind === 'album' ? track.artist : `${track.artist} · ${track.album}`}</small>
                      </span>
                      <Icon name="arrow_forward" />
                    </button>
                  ))}
                </div>
              </>
            )}
          </div>
          <button className="search-page__browse-artists" type="button" onClick={onOpenArtists}>
            <Icon name="groups" /> Ver todos os artistas <Icon name="arrow_forward" />
          </button>
        </div>
      </div>
    </section>
  );
}
