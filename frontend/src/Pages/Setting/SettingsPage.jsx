import React, { useState, useEffect, useRef } from 'react';
import { SERVER_URL } from '../../config';
import Avatar from '../../Components/Common/Avatar';

const SettingsPage = ({ currentUser, onDataNeedsRefresh }) => {
    const [displayName, setDisplayName] = useState(currentUser.display_name || currentUser.username);
    const [error, setError] = useState('');
    const [hiddenChats, setHiddenChats] = useState([]);
    const [selectedAvatarFile, setSelectedAvatarFile] = useState(null);
    const [avatarPreviewUrl, setAvatarPreviewUrl] = useState(null);
    const [isUploadingAvatar, setIsUploadingAvatar] = useState(false);
    const avatarInputRef = useRef(null);

    useEffect(() => {
        setDisplayName(currentUser.display_name || currentUser.username);
    }, [currentUser.display_name, currentUser.username]);

    useEffect(() => {
        const fetchHiddenChats = async () => {
            const token = localStorage.getItem('token');
            const response = await fetch(`${SERVER_URL}/api/conversations/hidden`, {
                headers: { 'Authorization': `Bearer ${token}` }
            });
            if (response.ok) setHiddenChats(await response.json());
        };
        fetchHiddenChats();
    }, []);

    useEffect(() => {
        return () => { if (avatarPreviewUrl) URL.revokeObjectURL(avatarPreviewUrl); };
    }, [avatarPreviewUrl]);

    const handleUnhideChat = async (chat) => {
        const token = localStorage.getItem('token');
        const response = await fetch(`${SERVER_URL}/api/conversations/hidden/${chat.type}/${chat.id}`, {
            method: 'DELETE',
            headers: { 'Authorization': `Bearer ${token}` }
        });
        if (response.ok) {
            setHiddenChats(prev => prev.filter(c => c.id !== chat.id));
            alert(`Chat with ${chat.name} has been restored.`);
        } else {
            alert('Failed to unhide chat.');
        }
    };

    const handleAvatarFileChange = (event) => {
        const file = event.target.files?.[0];
        if (!file) return;
        if (!file.type.startsWith('image/')) return alert('Please select an image file.');
        if (file.size > 5 * 1024 * 1024) return alert('Please select an image smaller than 5 MB.');
        
        if (avatarPreviewUrl) URL.revokeObjectURL(avatarPreviewUrl);
        setSelectedAvatarFile(file);
        setAvatarPreviewUrl(URL.createObjectURL(file));
    };

    const resetAvatarSelection = () => {
        setSelectedAvatarFile(null);
        if (avatarPreviewUrl) URL.revokeObjectURL(avatarPreviewUrl);
        setAvatarPreviewUrl(null);
        if (avatarInputRef.current) avatarInputRef.current.value = '';
    };

    // --- START: MODIFIED UPLOAD LOGIC ---
    const handleUploadAvatar = async () => {
        if (!selectedAvatarFile) return;
        setIsUploadingAvatar(true);
        setError('');
        try {
            const token = localStorage.getItem('token');
            const formData = new FormData();
            formData.append('avatar', selectedAvatarFile);

            const response = await fetch(`${SERVER_URL}/api/settings/avatar`, {
                method: 'POST',
                headers: { 'Authorization': `Bearer ${token}` },
                body: formData
            });

            if (!response.ok) {
                const data = await response.json();
                throw new Error(data.message || 'Failed to update profile picture.');
            }
            
            // This is the key change: Tell App.jsx to refresh the user's data from the server.
            await onDataNeedsRefresh(); 
            
            resetAvatarSelection();
            alert('Profile picture updated successfully!');
        } catch (err) {
            setError(err.message);
            alert(err.message);
        } finally {
            setIsUploadingAvatar(false);
        }
    };
    // --- END: MODIFIED UPLOAD LOGIC ---

    const handleUpdateDisplayName = async (e) => {
        e.preventDefault();
        setError('');
        if (displayName === (currentUser.display_name || currentUser.username)) return;
        try {
            const token = localStorage.getItem('token');
            const response = await fetch(`${SERVER_URL}/api/settings/display-name`, {
                method: 'PUT',
                headers: { 'Content-Type': 'application/json', 'Authorization': `Bearer ${token}` },
                body: JSON.stringify({ newDisplayName: displayName }),
            });
            if (!response.ok) throw new Error((await response.json()).message);
            
            // Also use the refresh function here for consistency
            await onDataNeedsRefresh();
            alert('Display name updated successfully!');
        } catch (err) {
            setError(err.message);
        }
    };

    return (
        <div className="max-w-xl mx-auto p-4 font-sans h-full overflow-y-auto">
            <div className="bg-white p-6 rounded-lg shadow-md mb-6">
                <h1 className="text-2xl font-bold mb-6 text-center">User Settings</h1>
                {error && <p className="text-red-500 bg-red-100 p-3 rounded-md mb-4">{error}</p>}
                <div className="flex flex-col items-center mb-4">
                    <div className="relative">
                        {avatarPreviewUrl ? (
                            <img src={avatarPreviewUrl} alt="Avatar preview" className="w-32 h-32 rounded-full object-cover border-4 border-blue-200 shadow-md" />
                        ) : (
                            <Avatar user={currentUser} size="w-32 h-32" />
                        )}
                    </div>
                    <div className="mt-4 flex flex-col items-center gap-2">
                        <button type="button" className="px-4 py-2 rounded-lg bg-blue-500 text-white hover:bg-blue-600">Choose Photo</button>
                        {selectedAvatarFile && (
                            <div className="flex items-center gap-2">
                                <button type="button" onClick={handleUploadAvatar} disabled={isUploadingAvatar} className="px-4 py-2 rounded-lg bg-green-500 text-white hover:bg-green-600 disabled:bg-green-300">
                                    {isUploadingAvatar ? 'Saving...' : 'Save Photo'}
                                </button>
                                <button type="button" onClick={resetAvatarSelection} className="px-4 py-2 rounded-lg bg-gray-200 text-gray-700 hover:bg-gray-300">Cancel</button>
                            </div>
                        )}
                        <input ref={avatarInputRef} type="file" accept="image/*" className="hidden" onChange={handleAvatarFileChange} />
                    </div>
                </div>
                <div className="mb-6">
                    <label htmlFor="username" className="font-semibold block mb-2">Username (Cannot be changed)</label>
                    <input id="username" type="text" value={currentUser.username} className="w-full px-4 py-2 border border-gray-200 bg-gray-100 text-gray-500 rounded-lg focus:outline-none" readOnly />
                </div>
                <form onSubmit={handleUpdateDisplayName}>
                    <label htmlFor="displayName" className="font-semibold block mb-2">Display Name</label>
                    <div className="flex gap-2">
                        <input id="displayName" type="text" value={displayName} onChange={(e) => setDisplayName(e.target.value)} className="flex-1 px-4 py-2 border border-gray-300 rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500" />
                        <button type="submit" className="bg-green-500 text-white px-6 py-2 rounded-lg hover:bg-green-600 disabled:bg-gray-400" disabled={displayName === (currentUser.display_name || currentUser.username)}>Save</button>
                    </div>
                </form>
            </div>
            <div className="bg-white p-6 rounded-lg shadow-md">
                <h2 className="text-xl font-bold mb-4">Hidden Chats</h2>
                {/* ... Hidden Chats JSX ... */}
            </div>
        </div>
    );
};

export default SettingsPage;