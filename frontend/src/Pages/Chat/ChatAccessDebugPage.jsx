import React from 'react';
import { useParams, useLocation, Link, useNavigate } from 'react-router-dom';

const defaultMessage = 'คุณต้องยืนยันความเป็นเพื่อนก่อนจึงจะสามารถเปิดห้องแชทนี้ได้.';

const ChatAccessDebugPage = () => {
    const { username } = useParams();
    const location = useLocation();
    const navigate = useNavigate();

    const reasonCode = location.state?.reason ?? 'friendship_required';
    const message = location.state?.message ?? defaultMessage;
    const friendshipStatus = location.state?.friendshipStatus ?? 'none';

    return (
        <div className="flex flex-1 flex-col items-center justify-center gap-6 p-6 text-center bg-white">
            <div>
                <h1 className="text-2xl font-semibold text-gray-800">Chat Access Restricted</h1>
                <p className="mt-2 text-sm text-gray-600">{message}</p>
            </div>

            {username && (
                <div className="text-sm text-gray-500">
                    <p className="font-medium text-gray-700">Target user: <span className="text-gray-900">@{username}</span></p>
                    <p className="mt-1">Current friendship status: <span className="uppercase tracking-wide text-gray-700">{friendshipStatus}</span></p>
                </div>
            )}

            <div className="flex flex-wrap items-center justify-center gap-3">
                <Link to="/friends" className="rounded-md bg-blue-500 px-4 py-2 text-white shadow hover:bg-blue-600">
                    เปิดรายชื่อเพื่อน
                </Link>
                <Link to="/search" className="rounded-md bg-gray-100 px-4 py-2 text-gray-700 shadow hover:bg-gray-200">
                    ค้นหาเพื่อนใหม่
                </Link>
                <button
                    type="button"
                    onClick={() => navigate(-1)}
                    className="rounded-md border border-gray-300 px-4 py-2 text-gray-600 hover:bg-gray-100"
                >
                    กลับหน้าก่อนหน้า
                </button>
            </div>

            <p className="text-xs uppercase tracking-wider text-gray-400">
                Reason code: {reasonCode}
            </p>
        </div>
    );
};

export default ChatAccessDebugPage;
