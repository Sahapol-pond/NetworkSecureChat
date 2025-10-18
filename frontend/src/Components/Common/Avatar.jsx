import React, { useState, useEffect } from 'react';
import defaultAvatar from '../../assets/default-avatar.svg';
import { SERVER_URL } from '../../config';

const Avatar = ({ user, size = 'w-10 h-10', className = '' }) => {
    const [imageSrc, setImageSrc] = useState(defaultAvatar);

    useEffect(() => {
        const rawAvatarUrl = user?.avatar_url ?? user?.avatarUrl ?? null;

        if (!rawAvatarUrl) {
            setImageSrc(defaultAvatar);
            return;
        }

        let finalUrl;
        if (/^https?:\/\//i.test(rawAvatarUrl)) {
            finalUrl = rawAvatarUrl;
        } else {
            const normalizedPath = rawAvatarUrl.startsWith('/') ? rawAvatarUrl : `/${rawAvatarUrl}`;
            finalUrl = `${SERVER_URL}${normalizedPath}`;
        }
        
        // Append a timestamp to the URL to force the browser to reload the image
        const urlWithCacheBust = `${finalUrl}?v=${Date.now()}`;
        
        setImageSrc(urlWithCacheBust);

    }, [user?.avatar_url, user?.avatarUrl]); // Re-run this effect only when the avatar URL changes

    const username = user?.display_name || user?.username || 'User';

    return (
        <div className={`relative ${size} flex-shrink-0`}>
            <img
                src={imageSrc}
                alt={`${username} avatar`}
                className={`w-full h-full rounded-full object-cover border-2 border-gray-200 bg-gray-300 ${className}`}
                onError={(event) => {
                    if (event.currentTarget.src !== defaultAvatar) {
                        event.currentTarget.onerror = null;
                        event.currentTarget.src = defaultAvatar;
                    }
                }}
            />
        </div>
    );
};

export default Avatar;