
import React, { useEffect, useState, useCallback } from 'react';
import { SERVER_URL } from '../../config';
import Avatar from '../../Components/Common/Avatar';
import { getRoleMeta } from '../../utils/roleLabels';

const RoleManagementPage = ({ currentUser }) => {
    const [users, setUsers] = useState([]);
    const [roles, setRoles] = useState([]);
    const [isLoading, setIsLoading] = useState(true);
    const [error, setError] = useState('');
    const [success, setSuccess] = useState('');
    const [updatingUserId, setUpdatingUserId] = useState(null);
    const [pendingUsers, setPendingUsers] = useState([]);
    const [pendingActionId, setPendingActionId] = useState(null);

    const fetchData = useCallback(async () => {
        setIsLoading(true);
        setError('');
        try {
            const token = localStorage.getItem('token');
            const [usersRes, rolesRes, pendingRes] = await Promise.all([
                fetch(`${SERVER_URL}/api/admin/users`, {
                    headers: { Authorization: `Bearer ${token}` }
                }),
                fetch(`${SERVER_URL}/api/admin/roles`, {
                    headers: { Authorization: `Bearer ${token}` }
                }),
                fetch(`${SERVER_URL}/api/admin/pending-users`, {
                    headers: { Authorization: `Bearer ${token}` }
                })
            ]);

            if (!usersRes.ok) {
                const err = await usersRes.json();
                throw new Error(err.message || 'Failed to load users.');
            }
            if (!rolesRes.ok) {
                const err = await rolesRes.json();
                throw new Error(err.message || 'Failed to load roles.');
            }
            if (!pendingRes.ok) {
                const err = await pendingRes.json();
                throw new Error(err.message || 'Failed to load pending users.');
            }

            const usersData = await usersRes.json();
            const rolesData = await rolesRes.json();
            const pendingData = await pendingRes.json();
            setUsers(usersData.map(u => ({
                ...u,
                role: (u.role || 'user').toLowerCase(),
                is_approved: u.is_approved ?? true
            })));
            const normalizedRoles = Array.from(new Set(rolesData.map(r => (r.name || '').toLowerCase()).filter(Boolean)));
            setRoles(normalizedRoles);
            setPendingUsers(pendingData || []);
        } catch (err) {
            console.error('Role management load error:', err);
            setError(err.message);
        } finally {
            setIsLoading(false);
        }
    }, []);

    useEffect(() => {
        fetchData();
    }, [fetchData]);

    const handleRoleChange = async (userId, newRole) => {
        setError('');
        setSuccess('');
        setUpdatingUserId(userId);
        try {
            const token = localStorage.getItem('token');
            const response = await fetch(`${SERVER_URL}/api/admin/users/${userId}/role`, {
                method: 'PUT',
                headers: {
                    'Content-Type': 'application/json',
                    Authorization: `Bearer ${token}`
                },
                body: JSON.stringify({ role: newRole })
            });

            if (!response.ok) {
                const err = await response.json();
                throw new Error(err.message || 'Failed to update role.');
            }

            setUsers(prev => prev.map(u => (u.id === userId ? { ...u, role: newRole } : u)));
            setSuccess('Role updated successfully.');
        } catch (err) {
            console.error('Update role error:', err);
            setError(err.message);
        } finally {
            setUpdatingUserId(null);
        }
    };

    const handleApprovePending = async (userId) => {
        setError('');
        setSuccess('');
        setPendingActionId(userId);
        try {
            const token = localStorage.getItem('token');
            const response = await fetch(`${SERVER_URL}/api/admin/pending-users/${userId}/approve`, {
                method: 'POST',
                headers: { Authorization: `Bearer ${token}` }
            });
            const data = await response.json();
            if (!response.ok) {
                throw new Error(data.message || 'Failed to approve user.');
            }
            setPendingUsers(prev => prev.filter(user => user.id !== userId));
            setUsers(prev => prev.map(user => user.id === userId ? { ...user, is_approved: true } : user));
            setSuccess('User approved successfully.');
        } catch (err) {
            console.error('Approve user error:', err);
            setError(err.message);
        } finally {
            setPendingActionId(null);
        }
    };

    const handleRejectPending = async (userId) => {
        setError('');
        setSuccess('');
        setPendingActionId(userId);
        try {
            const token = localStorage.getItem('token');
            const response = await fetch(`${SERVER_URL}/api/admin/pending-users/${userId}`, {
                method: 'DELETE',
                headers: { Authorization: `Bearer ${token}` }
            });
            const data = await response.json();
            if (!response.ok) {
                throw new Error(data.message || 'Failed to reject user.');
            }
            setPendingUsers(prev => prev.filter(user => user.id !== userId));
            setUsers(prev => prev.filter(user => user.id !== userId));
            setSuccess('User registration rejected.');
        } catch (err) {
            console.error('Reject user error:', err);
            setError(err.message);
        } finally {
            setPendingActionId(null);
        }
    };

    if (!currentUser || currentUser.role !== 'super-admin') {
        return <div className="p-6 text-center text-red-500">Access denied.</div>;
    }

    if (isLoading) {
        return <div className="p-6 text-center">Loading role management...</div>;
    }

    return (
        <div className="max-w-4xl mx-auto p-6 font-sans space-y-6 overflow-y-auto">
            <div>
                <h1 className="text-3xl font-bold text-gray-800">Admin Role Management</h1>
                <p className="text-sm text-gray-500 mt-1">Assign application roles to users. You cannot change your own role.</p>
            </div>

            {error && <div className="bg-red-100 text-red-700 px-4 py-2 rounded-md">{error}</div>}
            {success && <div className="bg-green-100 text-green-700 px-4 py-2 rounded-md">{success}</div>}

            <div className="bg-white p-4 rounded-lg shadow-md">
                <div className="flex items-center justify-between mb-3">
                    <h2 className="text-lg font-semibold text-gray-800">Pending Registrations</h2>
                    <button
                        type="button"
                        onClick={fetchData}
                        className="text-sm text-blue-500 hover:underline"
                    >
                        Refresh
                    </button>
                </div>
                {pendingUsers.length === 0 ? (
                    <p className="text-sm text-gray-500">No pending user registrations.</p>
                ) : (
                    <ul className="space-y-3">
                        {pendingUsers.map(user => (
                            <li key={user.id} className="flex items-center justify-between bg-gray-50 rounded-lg px-3 py-2">
                                <div className="flex items-center gap-3">
                                    <Avatar user={user} size="w-10 h-10" />
                                    <div>
                                        <p className="font-semibold text-gray-800">{user.username}</p>
                                        {user.display_name && user.display_name !== user.username && (
                                            <p className="text-xs text-gray-500">Display name: {user.display_name}</p>
                                        )}
                                    </div>
                                </div>
                                <div className="flex items-center gap-2">
                                    <button
                                        type="button"
                                        onClick={() => handleApprovePending(user.id)}
                                        disabled={pendingActionId === user.id}
                                        className="px-3 py-1 rounded-md text-sm font-semibold bg-green-500 text-white hover:bg-green-600 disabled:bg-green-300"
                                    >
                                        {pendingActionId === user.id ? 'Approving...' : 'Approve'}
                                    </button>
                                    <button
                                        type="button"
                                        onClick={() => handleRejectPending(user.id)}
                                        disabled={pendingActionId === user.id}
                                        className="px-3 py-1 rounded-md text-sm font-semibold bg-red-500 text-white hover:bg-red-600 disabled:bg-red-300"
                                    >
                                        {pendingActionId === user.id ? 'Removing...' : 'Reject'}
                                    </button>
                                </div>
                            </li>
                        ))}
                    </ul>
                )}
            </div>

            <div className="bg-white rounded-lg shadow-md overflow-hidden">
                <table className="min-w-full divide-y divide-gray-200">
                    <thead className="bg-gray-50">
                        <tr>
                            <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">User</th>
                            <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Role</th>
                            <th className="px-4 py-3 text-left text-xs font-medium text-gray-500 uppercase tracking-wider">Status</th>
                        </tr>
                    </thead>
                    <tbody className="bg-white divide-y divide-gray-200">
                        {users.map(user => {
                            const roleMeta = getRoleMeta(user.role);
                            const isSelf = user.id === currentUser.id;
                            const isPending = !user.is_approved;
                            return (
                                <tr key={user.id} className="hover:bg-gray-50">
                                    <td className="px-4 py-3">
                                        <div className="flex items-center gap-3">
                                            <Avatar user={user} size="w-10 h-10" />
                                            <div>
                                                <p className="font-semibold text-gray-800">{user.username}</p>
                                                {roleMeta && (
                                                    <span className={`inline-flex items-center px-2 py-0.5 text-[11px] font-semibold rounded-full ${roleMeta.classes}`}>
                                                        {roleMeta.label}
                                                    </span>
                                                )}
                                            </div>
                                        </div>
                                    </td>
                                    <td className="px-4 py-3">
                                        <select
                                            className="border rounded-md px-3 py-2 text-sm focus:outline-none focus:ring-2 focus:ring-blue-500"
                                            value={(user.role || 'user').toLowerCase()}
                                            onChange={(e) => handleRoleChange(user.id, e.target.value)}
                                            disabled={isSelf || updatingUserId === user.id || isPending}
                                        >
                                            {['user', ...roles.filter(r => r !== 'user')].map(roleName => (
                                                <option key={roleName} value={roleName}>
                                                    {roleName.replace(/-/g, ' ').replace(/\b\w/g, char => char.toUpperCase())}
                                                </option>
                                            ))}
                                        </select>
                                    </td>
                                    <td className="px-4 py-3 text-sm text-gray-500">
                                        {isSelf
                                            ? 'Your account'
                                            : updatingUserId === user.id
                                                ? 'Saving...'
                                                : isPending
                                                    ? (
                                                        <span className="text-yellow-600 font-medium">
                                                            Pending approval
                                                        </span>
                                                    )
                                                    : (
                                                        <span className="text-green-600 font-medium">
                                                            Approved
                                                        </span>
                                                    )}
                                    </td>
                                </tr>
                            );
                        })}
                    </tbody>
                </table>
            </div>
        </div>
    );
};

export default RoleManagementPage;
