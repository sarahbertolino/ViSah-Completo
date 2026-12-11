import { useCallback, useEffect, useMemo, useRef, useState } from 'react';
import {
  Navigate,
  Route,
  Routes,
  useLocation,
  useNavigate,
} from 'react-router-dom';
import { RequireAdmin } from './app/guards/RequireAdmin';
import { RequireAuth } from './app/guards/RequireAuth';
import { NotFoundPage } from './app/NotFoundPage';
import { AdminPage } from './components/AdminPage';
import type { ClusterItem } from './components/ArtistAlbumCluster';
import { ArtistDirectory } from './components/ArtistDirectory';
import { AuthPage } from './components/AuthPage';
import { CatalogAlbumPanel } from './components/CatalogAlbumPanel';
import { Header } from './components/Header';
import { DemoPlayer } from './components/DemoPlayer';
import { ProfilePage } from './components/ProfilePage';
import { CatalogPage } from './pages/CatalogPage';
import { SearchPage } from './pages/SearchPage';
import { WelcomePage } from './pages/WelcomePage';
import { useFavorites } from './hooks/useFavorites';
import { clearAuthToken, getAuthToken } from './services/apiClient';
import { getProfile, updateProfile, uploadProfilePhoto } from './services/profileApi';
import { signOut } from './services/authApi';
import type { UserProfile } from './services/models';
import { buildRecommendations } from './utils/recommendations';
import { useCatalog } from './hooks/useCatalog';
import { useCatalogSearch } from './hooks/useCatalogSearch';
import './App.css';
import './styles/discovery-profile.css';
import './styles/artist-cards.css';
import './styles/catalog-stage.css';
import './styles/player.css';
import './styles/catalog-overlays.css';
import './styles/account-ui.css';
import './styles/catalog-live.css';
import './styles/catalog-overrides.css';
import './styles/admin.css';
import './styles/search-page.css';
import './styles/welcome-page.css';

function App() {
  const location = useLocation();
  const navigateTo = useNavigate();
  const [user, setUser] = useState<UserProfile | null>(null);
  const [authLoading, setAuthLoading] = useState(() => Boolean(getAuthToken()));
  const route =
    location.pathname === '/' && !user
      ? authLoading
        ? 'auth'
        : 'welcome'
      : location.pathname === '/artistas'
        ? 'artists'
        : location.pathname === '/perfil'
          ? 'profile'
          : location.pathname === '/admin'
            ? 'admin'
            : location.pathname === '/entrar'
              ? 'auth'
              : location.pathname === '/pesquisar'
                ? 'search'
                : 'catalog';
  const activeNav =
    route === 'artists'
      ? 'Explorar'
      : route === 'admin'
        ? 'Administração'
        : route === 'profile' || route === 'auth' || route === 'welcome'
          ? ''
          : route === 'search'
            ? 'Pesquisar'
            : 'Catálogo';
  const [catalogError, setCatalogError] = useState('');
  const handleFavoriteError = useCallback(
    (message: string) => setCatalogError(message),
    []
  );
  const { favorites, refreshFavorites, toggleFavorite } =
    useFavorites(handleFavoriteError);
  const {
    tracks,
    visibleTracks,
    artists,
    genres,
    moods,
    genreId,
    setGenreId,
    moodId,
    setMoodId,
    selected,
    setSelected,
    playing,
    setPlaying,
    album,
    setAlbum,
    catalogLoading,
    filterLoading,
    refreshCatalog,
    selectTrack,
  } = useCatalog(user?.id ?? null, refreshFavorites, setCatalogError);
  const search = useCatalogSearch(setCatalogError);

  useEffect(() => {
    const token = getAuthToken();
    if (!token) {
      setAuthLoading(false);
      return;
    }
    getProfile()
      .then((profile) => {
        setUser(profile);
      })
      .catch(() => {
        clearAuthToken();
        setUser(null);
        navigateTo('/', { replace: true });
      })
      .finally(() => setAuthLoading(false));
  }, [navigateTo]);

  const navigate = (item: string) => {
    if (!user) {
      navigateTo('/entrar', { replace: true });
      return;
    }
    if (item === 'Pesquisar') {
      search.close();
      navigateTo('/pesquisar');
      return;
    }
    search.close();
    if (item === 'Explorar') {
      navigateTo('/artistas');
    } else if (item === 'Perfil' || item === 'Editar perfil') {
      navigateTo('/perfil');
    } else if (
      (item === 'Admin' || item === 'Administração') &&
      user.role === 'Admin'
    ) {
      navigateTo('/admin');
    } else if (item === 'Catálogo' || item === 'Administração') {
      navigateTo('/');
    }
  };

  const logout = async () => {
    try {
      await signOut();
    } catch {
      clearAuthToken();
    }
    setUser(null);
    setSelected(null);
    setPlaying(false);
    navigateTo('/', { replace: true });
  };

  const authenticated = (profile: UserProfile) => {
    setUser(profile);
    const requestedPath = (
      location.state as { from?: { pathname?: string } } | null
    )?.from?.pathname;
    navigateTo(requestedPath ?? '/perfil', { replace: true });
  };

  const saveProfile = async (name: string, password: string) => {
    if (!user) return;
    await updateProfile({ name, photoUrl: user.photoUrl, password });
    setUser({ ...user, name: name.trim() });
  };

  const saveProfilePhoto = async (file: File) => {
    const result = await uploadProfilePhoto(file);
    setUser((current) => current ? { ...current, photoUrl: result.photoUrl } : current);
  };

  const filteredGenres = genres.map((genre) => genre.name);
  const filteredMoods = moods.map((mood) => mood.name);
  const selectedGenre =
    genres.find((genre) => genre.id === genreId)?.name ?? '';
  const selectedMood = moods.find((mood) => mood.id === moodId)?.name ?? '';
  const previousClusterTrackIds = useRef<Set<number>>(new Set());

  const clusterItems = useMemo<ClusterItem[]>(
    () =>
      buildRecommendations(
        visibleTracks,
        selected,
        previousClusterTrackIds.current
      ),
    [visibleTracks, selected]
  );
  useEffect(() => {
    previousClusterTrackIds.current = new Set(
      clusterItems.map((item) => item.track.id)
    );
  }, [clusterItems]);

  return (
    <main
      className={`app-shell${route === 'catalog' ? 'app-shell--catalog' : ''}${route === 'artists' ? 'app-shell--artists' : ''}${route === 'profile' ? 'app-shell--profile' : ''}${route === 'search' ? 'app-shell--search' : ''}${route === 'auth' ? 'app-shell--auth' : ''}${route === 'welcome' ? 'app-shell--welcome' : ''}${route === 'admin' ? 'app-shell--admin' : ''}`}
      id="inicio"
    >
      <Header
        active={activeNav}
        user={user}
        onNavigate={navigate}
        onLogout={() => void logout()}
      />
      <Routes>
        <Route
          path="/"
          element={
            user ? (
              <CatalogPage
                genres={filteredGenres}
                moods={filteredMoods}
                genre={selectedGenre}
                mood={selectedMood}
                selected={selected}
                items={clusterItems}
                playing={playing}
                loading={catalogLoading && !tracks.length}
                filterLoading={filterLoading}
                error={catalogError}
                onGenreChange={(name) =>
                  setGenreId(
                    genres.find((genre) => genre.name === name)?.id ?? genreId
                  )
                }
                onMoodChange={(name) =>
                  setMoodId(
                    moods.find((mood) => mood.name === name)?.id ?? moodId
                  )
                }
                onSelectTrack={selectTrack}
                onTogglePlayback={() => setPlaying((value) => !value)}
                onOpenAlbum={setAlbum}
              />
            ) : authLoading ? (
              <div className="catalog-status"><span className="catalog-spinner" />Verificando sessão…</div>
            ) : (
              <WelcomePage onStart={() => navigateTo('/entrar')} />
            )
          }
        />
        <Route
          path="/entrar"
          element={
            authLoading ? (
              <div className="catalog-status">
                <span className="catalog-spinner" />
                Verificando sessão…
              </div>
            ) : user ? (
              <Navigate to="/" replace />
            ) : (
              <AuthPage
                onAuthenticated={authenticated}
                onBackToWelcome={() => navigateTo('/')}
              />
            )
          }
        />
        <Route
          element={
            <RequireAuth loading={authLoading} authenticated={Boolean(user)} />
          }
        >
          <Route
            path="/perfil"
            element={
              <ProfilePage
                profile={user!}
                favorites={tracks.filter((track) => favorites.has(track.id))}
                onSave={saveProfile}
                onPhotoChange={saveProfilePhoto}
                onToggleFavorite={(track) => void toggleFavorite(track)}
              />
            }
          />
          <Route
            path="/artistas"
            element={
              <ArtistDirectory
                artists={artists}
                tracks={tracks}
                moods={filteredMoods}
                selectedMood={selectedMood}
                initialArtistId={
                  (location.state as { artistId?: number } | null)?.artistId
                }
                onSelectMood={(name) =>
                  setMoodId(
                    moods.find((mood) => mood.name === name)?.id ?? moodId
                  )
                }
                onSelectSong={selectTrack}
              />
            }
          />
          <Route
            path="/pesquisar"
            element={
              <SearchPage
                query={search.query}
                results={search.results}
                busy={search.busy}
                error={catalogError}
                onQueryChange={search.setQuery}
                onSearch={(term) => void search.search(term)}
                onSelectTrack={(track) => {
                  selectTrack(track);
                  navigateTo('/');
                }}
                onOpenAlbum={(track) => {
                  setSelected(track);
                  setAlbum(track);
                  navigateTo('/');
                }}
                onOpenArtists={() => navigateTo('/artistas')}
              />
            }
          />
          <Route element={<RequireAdmin allowed={user?.role === 'Admin'} />}>
            <Route
              path="/admin"
              element={
                <AdminPage
                  tracks={tracks}
                  currentUserId={user?.id ?? 0}
                  onCreated={refreshCatalog}
                />
              }
            />
          </Route>
        </Route>
        <Route
          path="*"
          element={<NotFoundPage authenticated={Boolean(user)} />}
        />
      </Routes>

      {user && (
        <DemoPlayer
          track={selected}
          favorite={selected ? favorites.has(selected.id) : false}
          onToggleFavorite={() => void toggleFavorite(selected)}
        />
      )}
      {album && selected && (
        <CatalogAlbumPanel
          album={album}
          selectedTrack={selected}
          onClose={() => setAlbum(null)}
          onPlaySong={(track) => selectTrack(track)}
        />
      )}
    </main>
  );
}

export default App;
