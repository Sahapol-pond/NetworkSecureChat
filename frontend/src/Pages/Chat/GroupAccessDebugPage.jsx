import React from 'react';
import { useParams, useLocation, Link, useNavigate } from 'react-router-dom';

const defaultMessage = 'ไม่พบกลุ่มนี้หรือคุณอาจไม่มีสิทธิ์เข้าถึง.';

const GroupAccessDebugPage = () => {
    const { groupId } = useParams();
    const location = useLocation();
    const navigate = useNavigate();

    const reasonCode = location.state?.reason ?? 'group_access_issue';
    const message = location.state?.message ?? defaultMessage;
    const membershipStatus = location.state?.membershipStatus ?? 'unknown';
    const groupName = location.state?.groupName ?? null;

    return (
        <div className="flex flex-1 flex-col items-center justify-center gap-6 p-6 text-center bg-white">
            <div>
                <h1 className="text-2xl font-semibold text-gray-800">Group Chat Restricted</h1>
                <p className="mt-2 text-sm text-gray-600">{message}</p>
            </div>

            <div className="text-sm text-gray-500">
                {groupName && (
                    <p className="font-medium text-gray-700">
                        Group name: <span className="text-gray-900">{groupName}</span>
                    </p>
                )}
                <p className="font-medium text-gray-700">
                    Group id: <span className="text-gray-900">{groupId}</span>
                </p>
                <p className="mt-1">
                    Membership status: <span className="uppercase tracking-wide text-gray-700">{membershipStatus}</span>
                </p>
            </div>

            <div className="flex flex-wrap items-center justify-center gap-3">
                <Link to="/" className="rounded-md bg-blue-500 px-4 py-2 text-white shadow hover:bg-blue-600">
                    กลับหน้ารายการแชท
                </Link>
                <Link to="/search" className="rounded-md bg-gray-100 px-4 py-2 text-gray-700 shadow hover:bg-gray-200">
                    ค้นหากลุ่มและเพื่อน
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

export default GroupAccessDebugPage;
