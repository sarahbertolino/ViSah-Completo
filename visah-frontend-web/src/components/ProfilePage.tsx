import { useEffect, useRef, useState, type ChangeEvent, type FormEvent } from 'react';
import { Icon } from './Icon';
import type { UserProfile } from '../services/models';
import type { Track } from '../types/catalog';

const avatar = '/profile-placeholder.svg';

type ProfilePageProps = {
  profile: UserProfile;
  favorites: Track[];
  onSave: (name: string, password: string) => Promise<void>;
  onPhotoChange: (file: File) => Promise<string>;
  onToggleFavorite: (track: Track) => void;
};

export function ProfilePage({
  profile,
  favorites,
  onSave,
  onPhotoChange,
  onToggleFavorite,
}: ProfilePageProps) {
  const [name, setName] = useState(profile.name);
  const [editingName, setEditingName] = useState(false);
  const [nameRowWidth, setNameRowWidth] = useState<number | null>(null);
  const [password, setPassword] = useState('');
  const [saved, setSaved] = useState(false);
  const [error, setError] = useState('');
  const nameRowRef = useRef<HTMLDivElement>(null);
  const nameInputRef = useRef<HTMLInputElement>(null);
  const photoInputRef = useRef<HTMLInputElement>(null);
  const [photoBusy, setPhotoBusy] = useState(false);
  const [photoPreviewUrl, setPhotoPreviewUrl] = useState<string | null>(null);
  const [showPhotoPreview, setShowPhotoPreview] = useState(false);
  const displayedPhoto = photoPreviewUrl || profile.photoUrl || avatar;

  useEffect(() => setName(profile.name), [profile.name]);

  useEffect(
    () => () => {
      if (photoPreviewUrl?.startsWith('blob:')) URL.revokeObjectURL(photoPreviewUrl);
    },
    [photoPreviewUrl]
  );

  const measureTextWidth = (text: string, element: HTMLElement | null) => {
    if (!element) return text.length * 14;
    const context = document.createElement('canvas').getContext('2d');
    if (!context) return text.length * 14;
    const style = window.getComputedStyle(element);
    context.font = `${style.fontWeight} ${style.fontSize} ${style.fontFamily}`;
    return Math.ceil(context.measureText(text).width);
  };

  const toggleNameEditor = () => {
    if (editingName) {
      const mobileScale = window.matchMedia('(max-width: 760px)').matches
        ? 0.68
        : 0.7;
      const maxWidth = Math.min(540, window.innerWidth * mobileScale - 32);
      setNameRowWidth(
        Math.min(measureTextWidth(name, nameInputRef.current) + 14, maxWidth)
      );
      setEditingName(false);
      return;
    }

    const currentWidth =
      nameRowRef.current?.getBoundingClientRect().width ?? 300;
    const mobileScale = window.matchMedia('(max-width: 760px)').matches
      ? 0.68
      : 0.7;
    const maxWidth = Math.min(540, window.innerWidth * mobileScale - 32);
    setNameRowWidth(currentWidth);
    setEditingName(true);
    requestAnimationFrame(() =>
      setNameRowWidth(Math.min(maxWidth, Math.max(currentWidth + 120, 340)))
    );
  };

  const saveProfile = async (event: FormEvent<HTMLFormElement>) => {
    event.preventDefault();
    if (editingName) toggleNameEditor();
    setError('');
    try {
      await onSave(name, password);
      setPassword('');
      setSaved(true);
      window.setTimeout(() => setSaved(false), 2200);
    } catch (saveError) {
      setError(
        saveError instanceof Error
          ? saveError.message
          : 'Não foi possível salvar o perfil.'
      );
    }
  };

  const changePhoto = async (event: ChangeEvent<HTMLInputElement>) => {
    const file = event.target.files?.[0];
    event.target.value = '';
    if (!file) return;
    setError('');
    setPhotoBusy(true);
    setPhotoPreviewUrl(URL.createObjectURL(file));
    try {
      const savedPhotoUrl = await onPhotoChange(file);
      setPhotoPreviewUrl(savedPhotoUrl);
      setSaved(true);
      window.setTimeout(() => setSaved(false), 2200);
    } catch (photoError) {
      setPhotoPreviewUrl(null);
      setError(photoError instanceof Error ? photoError.message : 'Não foi possível atualizar a foto.');
    } finally {
      setPhotoBusy(false);
    }
  };

  return (
    <section className="profile-page" aria-label="Editar perfil">
      <div className="profile-page__content">
        <header className="profile-hero">
          <div className="profile-avatar-editor">
            <img
              className="profile-hero__avatar"
              src={displayedPhoto}
              alt={`Foto de perfil de ${profile.name}`}
              onError={() => {
                setPhotoPreviewUrl(null);
                setError('A imagem foi enviada, mas não carregou. Tente outro arquivo.');
              }}
            />
            <input
              ref={photoInputRef}
              className="profile-avatar-editor__input"
              type="file"
              accept="image/jpeg,image/png,image/webp,image/gif"
              onChange={changePhoto}
              aria-label="Escolher nova foto de perfil"
            />
            <div className="profile-avatar-editor__actions">
              <button
                className="profile-avatar-editor__button"
                type="button"
                onClick={() => setShowPhotoPreview(true)}
              >
                <Icon name="visibility" />
                Visualizar foto
              </button>
              <button
                className="profile-avatar-editor__button"
                type="button"
                disabled={photoBusy}
                onClick={() => photoInputRef.current?.click()}
              >
                <Icon name={photoBusy ? 'progress_activity' : 'photo_camera'} />
                {photoBusy ? 'Enviando…' : 'Trocar foto'}
              </button>
            </div>
          </div>
          <div className="profile-hero__details">
            <div className="profile-hero__name-row">
              <div
                className="profile-hero__name-field"
                ref={nameRowRef}
                style={nameRowWidth ? { width: nameRowWidth } : undefined}
              >
                {editingName ? (
                  <input
                    ref={nameInputRef}
                    className="profile-hero__name-input"
                    autoFocus
                    value={name}
                    onChange={(event) => setName(event.target.value)}
                    aria-label="Nome do perfil"
                  />
                ) : (
                  <h1>{name}</h1>
                )}
              </div>
              <button
                className="profile-edit-icon"
                type="button"
                aria-label="Editar nome"
                onClick={toggleNameEditor}
              >
                <Icon name={editingName ? 'check' : 'edit'} />
              </button>
            </div>
            <div className="profile-hero__bio-row">
              <span className="profile-hero__bio">{profile.email}</span>
            </div>
          </div>
        </header>

        <form className="profile-form" onSubmit={saveProfile}>
          <div className="profile-form__heading">
            <h2>Editar perfil</h2>
            <button type="submit" className="profile-save-button">
              {saved ? 'Alterações salvas' : 'Salvar alterações'}
            </button>
          </div>
          <div className="profile-form__fields">
            <label>
              <span>E-mail</span>
              <input type="email" value={profile.email} readOnly />
            </label>
            <label>
              <span>
                Nova senha <small>(opcional)</small>
              </span>
              <input
                type="password"
                minLength={password ? 8 : undefined}
                value={password}
                onChange={(event) => setPassword(event.target.value)}
                placeholder="Deixe em branco para manter"
              />
            </label>
          </div>
          {error && (
            <p className="profile-form__error" role="alert">
              {error}
            </p>
          )}
        </form>

        <section
          className="profile-favorites"
          aria-labelledby="profile-favorites-heading"
        >
          <div className="profile-favorites__heading">
            <h2 id="profile-favorites-heading">Músicas curtidas</h2>
            <span>{favorites.length} músicas</span>
          </div>
          <ol className="profile-favorites__list">
            {favorites.map((track, index) => (
              <li className="profile-favorite" key={track.id}>
                <span className="profile-favorite__number">
                  {String(index + 1).padStart(2, '0')}
                </span>
                <div className="profile-favorite__info">
                  <strong>{track.title}</strong>
                  <small>{track.artist}</small>
                </div>
                <span className="profile-favorite__duration">
                  {track.duration}
                </span>
                <button
                  type="button"
                  className="profile-favorite__heart"
                  aria-label={`Descurtir ${track.title}`}
                  aria-pressed="true"
                  onClick={() => onToggleFavorite(track)}
                >
                  <Icon name="favorite" />
                </button>
              </li>
            ))}
            {favorites.length === 0 && (
              <li className="profile-favorites__empty">
                Você ainda não curtiu músicas.
              </li>
            )}
          </ol>
        </section>
        {showPhotoPreview && (
          <div
            className="profile-photo-preview"
            role="presentation"
            onClick={() => setShowPhotoPreview(false)}
          >
            <section
              className="profile-photo-preview__dialog"
              role="dialog"
              aria-modal="true"
              aria-label={`Foto de perfil de ${profile.name}`}
              onClick={(event) => event.stopPropagation()}
            >
              <button
                className="profile-photo-preview__close"
                type="button"
                aria-label="Fechar visualização da foto"
                onClick={() => setShowPhotoPreview(false)}
              >
                <Icon name="close" />
              </button>
              <img src={displayedPhoto} alt={`Foto de perfil de ${profile.name}`} />
              <strong>{profile.name}</strong>
            </section>
          </div>
        )}
      </div>
    </section>
  );
}
