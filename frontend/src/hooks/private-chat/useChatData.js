
import { useState, useEffect, useCallback } from 'react';
import { SERVER_URL } from '../../config';
import { pemToDer } from '../../utils/keyManager';

const safeReadJson = async (res) => {
    if (!res) return null;
    try {
        return await res.json();
    } catch (error) {
        return null;
    }
};

export const useChatData = (peerUsername) => {
    const [messages, setMessages] = useState([]);
    const [peerUser, setPeerUser] = useState(null);
    const [friendship, setFriendship] = useState(null);
    const [peerPublicKey, setPeerPublicKey] = useState(null);
    const [peerKeyVersion, setPeerKeyVersion] = useState(null);
    const [accessDeniedReason, setAccessDeniedReason] = useState(null);
    const [isLoading, setIsLoading] = useState(true);
    const [replyingToMessage, setReplyingToMessage] = useState(null);
    const [error, setError] = useState(null);




    const fetchData = useCallback(async () => {
        setIsLoading(true);
        setError(null);
        setPeerPublicKey(null);
        setPeerKeyVersion(null);
        setAccessDeniedReason(null);

        try {
            const token = localStorage.getItem('token');
            const authHeaders = { headers: { 'Authorization': `Bearer ${token}` } };
            const [historyRes, profileRes, keyRes] = await Promise.all([
                fetch(`${SERVER_URL}/api/chat/history/${peerUsername}`, authHeaders),
                fetch(`${SERVER_URL}/api/users/profile/${peerUsername}`, authHeaders),
                fetch(`${SERVER_URL}/api/keys/public/${peerUsername}`, authHeaders),
            ]);

            let historyData = [];
            let deniedReason = null;

            if (historyRes.status === 403) {
                const body = await safeReadJson(historyRes);
                deniedReason = {
                    code: 'friendship_required',
                    message: body?.message || 'You must be friends before you can open this chat.',
                };
            } else if (historyRes.status === 404) {
                const body = await safeReadJson(historyRes);
                deniedReason = {
                    code: 'user_not_found',
                    message: body?.message || `ไม่พบผู้ใช้ ${peerUsername}`,
                };
            } else if (historyRes.ok) {
                historyData = await historyRes.json();
            } else {
                const body = await safeReadJson(historyRes);
                throw new Error(body?.message || "Failed to fetch chat history.");
            }

            let profileData = null;
            if (profileRes.status === 404) {
                const body = await safeReadJson(profileRes);
                deniedReason = deniedReason ?? {
                    code: 'user_not_found',
                    message: body?.message || `ไม่พบผู้ใช้ ${peerUsername}`,
                };
            } else if (profileRes.ok) {
                profileData = await profileRes.json();
            } else {
                const body = await safeReadJson(profileRes);
                throw new Error(body?.message || "Failed to fetch user profile.");
            }

            let importedKey = null;
            if (deniedReason) {
                setPeerKeyVersion(null);
            } else if (keyRes.ok) {
                const keyData = await keyRes.json();
                importedKey = await window.crypto.subtle.importKey(
                    'spki',
                    pemToDer(keyData.publicKey),
                    { name: 'ECDH', namedCurve: 'P-256' },
                    true,
                    []
                );
                setPeerKeyVersion(keyData.keyVersion);
            } else if (keyRes.status === 404 || keyRes.status === 403) {
                setPeerKeyVersion(null);
            } else {
                setPeerKeyVersion(null);
                const body = await safeReadJson(keyRes);
                throw new Error(body?.message || `Could not retrieve ${peerUsername}'s public key.`);
            }
            
            setMessages(deniedReason ? [] : historyData);
            setPeerUser(profileData?.user || null);
            setFriendship(profileData?.friendship || null);
            setPeerPublicKey(importedKey);
            setAccessDeniedReason(deniedReason);
            
        } catch (err) {
            console.error("Failed to load chat data", err);
            setError(err.message || "An unknown error occurred.");
        } finally {
            setIsLoading(false);
        }
    }, [peerUsername]);


    useEffect(() => {
        if (peerUsername) {
            fetchData();
        }
    }, [peerUsername, fetchData]); 

    return {
        messages, setMessages,
        peerUser, setPeerUser,
        friendship, setFriendship,
        peerPublicKey, setPeerPublicKey,
        peerKeyVersion, setPeerKeyVersion,
        isLoading,
        replyingToMessage, setReplyingToMessage,
        fetchData,
        error,
        accessDeniedReason,
    };
};
