import React, { useState, useMemo } from 'react';

const CHOICES = [
    { id: 'rock', label: '✊ Rock', beats: 'scissors' },
    { id: 'paper', label: '✋ Paper', beats: 'rock' },
    { id: 'scissors', label: '✌️ Scissors', beats: 'paper' }
];

const getRoundOutcome = (player, bot) => {
    if (player === bot) return 'draw';
    const playerChoice = CHOICES.find(choice => choice.id === player);
    return playerChoice && playerChoice.beats === bot ? 'win' : 'lose';
};

const outcomeMessage = {
    win: 'คุณชนะ!',
    lose: 'บอทชนะ!',
    draw: 'เสมอกัน!'
};

const MiniGameModal = ({ onClose }) => {
    const [playerScore, setPlayerScore] = useState(0);
    const [botScore, setBotScore] = useState(0);
    const [roundHistory, setRoundHistory] = useState([]);

    const lastRound = roundHistory[0] ?? null;

    const handlePlay = (choiceId) => {
        const botChoice = CHOICES[Math.floor(Math.random() * CHOICES.length)];
        const outcome = getRoundOutcome(choiceId, botChoice.id);

        setRoundHistory(prev => [
            {
                id: Date.now(),
                playerChoice: choiceId,
                botChoice: botChoice.id,
                outcome
            },
            ...prev.slice(0, 9)
        ]);

        if (outcome === 'win') setPlayerScore(prev => prev + 1);
        if (outcome === 'lose') setBotScore(prev => prev + 1);
    };

    const handleReset = () => {
        setPlayerScore(0);
        setBotScore(0);
        setRoundHistory([]);
    };

    const formattedLastRound = useMemo(() => {
        if (!lastRound) return null;
        const playerLabel = CHOICES.find(choice => choice.id === lastRound.playerChoice)?.label ?? '';
        const botLabel = CHOICES.find(choice => choice.id === lastRound.botChoice)?.label ?? '';
        return {
            outcome: lastRound.outcome,
            playerLabel,
            botLabel,
            message: outcomeMessage[lastRound.outcome] ?? 'ผลลัพธ์ไม่ทราบ'
        };
    }, [lastRound]);

    return (
        <div className="fixed inset-0 z-50 flex items-center justify-center bg-black/40 p-4">
            <div className="w-full max-w-md rounded-xl bg-white shadow-2xl">
                <div className="flex items-center justify-between border-b px-5 py-4">
                    <h2 className="text-lg font-semibold text-gray-800">Mini Game: Rock · Paper · Scissors</h2>
                    <button
                        type="button"
                        onClick={() => {
                            onClose();
                        }}
                        className="rounded-full p-2 text-gray-500 hover:bg-gray-100 hover:text-gray-800"
                        aria-label="Close mini game"
                    >
                        ✕
                    </button>
                </div>

                <div className="px-5 py-4 space-y-4">
                    <div className="flex items-center justify-between rounded-lg bg-gray-50 px-4 py-3">
                        <div className="text-center">
                            <p className="text-xs uppercase tracking-widest text-gray-500">คุณ</p>
                            <p className="text-2xl font-bold text-blue-600">{playerScore}</p>
                        </div>
                        <div className="text-xs uppercase tracking-wide text-gray-400">VS</div>
                        <div className="text-center">
                            <p className="text-xs uppercase tracking-widest text-gray-500">บอท</p>
                            <p className="text-2xl font-bold text-pink-500">{botScore}</p>
                        </div>
                    </div>

                    <div>
                        <h3 className="text-sm font-semibold text-gray-700">เลือกท่าของคุณ</h3>
                        <div className="mt-3 grid grid-cols-1 gap-3 sm:grid-cols-3">
                            {CHOICES.map(choice => (
                                <button
                                    key={choice.id}
                                    type="button"
                                    onClick={() => handlePlay(choice.id)}
                                    className="rounded-lg border border-gray-200 px-3 py-3 text-sm font-medium text-gray-700 transition hover:border-blue-500 hover:bg-blue-50 hover:text-blue-600"
                                >
                                    {choice.label}
                                </button>
                            ))}
                        </div>
                    </div>

                    {formattedLastRound ? (
                        <div className="rounded-lg border border-gray-200 bg-white px-4 py-3 text-sm text-gray-700">
                            <p className="font-semibold text-gray-800">{formattedLastRound.message}</p>
                            <p className="mt-1 text-xs text-gray-500">
                                คุณเลือก {formattedLastRound.playerLabel} · บอทเลือก {formattedLastRound.botLabel}
                            </p>
                        </div>
                    ) : (
                        <div className="rounded-lg border border-dashed border-gray-200 px-4 py-3 text-sm text-gray-400">
                            เริ่มตานัดแรกเพื่อดูผลลัพธ์ที่นี่
                        </div>
                    )}

                    <div>
                        <h3 className="text-sm font-semibold text-gray-700 mb-2">ประวัติ 10 ตาล่าสุด</h3>
                        {roundHistory.length === 0 ? (
                            <p className="text-xs text-gray-400">ยังไม่มีประวัติการเล่น</p>
                        ) : (
                            <ul className="space-y-1 text-xs text-gray-600 max-h-32 overflow-y-auto pr-1">
                                {roundHistory.map(round => {
                                    const playerLabel = CHOICES.find(choice => choice.id === round.playerChoice)?.label ?? '';
                                    const botLabel = CHOICES.find(choice => choice.id === round.botChoice)?.label ?? '';
                                    return (
                                        <li key={round.id} className="flex justify-between rounded-md bg-gray-50 px-3 py-2">
                                            <span>{playerLabel} vs {botLabel}</span>
                                            <span className="font-semibold text-gray-700">{outcomeMessage[round.outcome] ?? round.outcome}</span>
                                        </li>
                                    );
                                })}
                            </ul>
                        )}
                    </div>
                </div>

                <div className="flex items-center justify-end border-t px-5 py-4">
                    <button
                        type="button"
                        onClick={handleReset}
                        className="rounded-lg border border-gray-300 px-4 py-2 text-sm font-medium text-gray-600 hover:bg-gray-100"
                    >
                        รีเซ็ตคะแนน
                    </button>
                </div>
            </div>
        </div>
    );
};

export default MiniGameModal;
