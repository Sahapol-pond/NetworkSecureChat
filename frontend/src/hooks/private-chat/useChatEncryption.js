
import { useState, useEffect } from 'react';
import { decryptMessage } from '../../utils/keyManager';

export const useChatEncryption = (messages, keyPair, peerPublicKey, peerUser) => {
    const [decryptedMessages, setDecryptedMessages] = useState([]);

    useEffect(() => {
        if (!keyPair?.privateKey || !peerPublicKey || !peerUser) {
            setDecryptedMessages(messages);
            return;
        }

        const decryptAll = async () => {
            const processedMessages = await Promise.all(
                messages.map(async (msg) => {
                    if (msg.isTemp || msg.is_unsent) {
                        return msg;
                    }

                    let decryptedTextContent = '';
                    let fileInfo = null;
                    let error = null;

                    const attachmentTypes = new Set(['encrypted_image', 'encrypted_file', 'encrypted_video']);

                    if (msg.type?.startsWith('encrypted') && msg.text) {
                        try {
                            const decryptedPayload = await decryptMessage(msg.text, peerPublicKey, keyPair.privateKey);
                            if (attachmentTypes.has(msg.type)) {
                                fileInfo = JSON.parse(decryptedPayload);
                                const fallbackLabel = msg.type === 'encrypted_image'
                                    ? 'Photo'
                                    : msg.type === 'encrypted_video'
                                        ? 'Video'
                                        : 'File';
                                decryptedTextContent = fileInfo.caption || fallbackLabel;
                            } else {
                                decryptedTextContent = decryptedPayload;
                            }
                        } catch (e) {
                            error = "🔒 Could not decrypt message.";
                        }
                    } else {
                        decryptedTextContent = msg.text;
                    }


                    let processedRepliedTo = null;
                    if (msg.repliedTo && msg.repliedTo.text) {
                        let decryptedRepliedText = "🔒 Encrypted message";
                        let repliedFileInfo = null;

                        try {
                            const decryptedRepliedPayload = await decryptMessage(msg.repliedTo.text, peerPublicKey, keyPair.privateKey);
                            if (msg.repliedTo.type && attachmentTypes.has(msg.repliedTo.type)) {
                                repliedFileInfo = JSON.parse(decryptedRepliedPayload);
                                let replyFallback = 'Attachment';
                                if (msg.repliedTo.type === 'encrypted_image') replyFallback = 'Photo';
                                else if (msg.repliedTo.type === 'encrypted_video') replyFallback = 'Video';
                                else replyFallback = 'File';
                                decryptedRepliedText = repliedFileInfo.caption || replyFallback;
                            } else {
                                decryptedRepliedText = decryptedRepliedPayload;
                            }
                        } catch (err) {

                        }
                        
                        processedRepliedTo = {
                            ...msg.repliedTo,
                            text: decryptedRepliedText,
                            fileInfo: repliedFileInfo,
                        };
                    }


                    return {
                        ...msg,
                        decryptedText: decryptedTextContent,
                        fileInfo: fileInfo,
                        error: error,
                        repliedTo: processedRepliedTo,
                    };
                })
            );
            setDecryptedMessages(processedMessages);
        };

        decryptAll();
    }, [messages, keyPair, peerPublicKey, peerUser]);

    return decryptedMessages;
};
