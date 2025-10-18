
const express = require('express');
const db = require('../config/db');
const authenticateToken = require('../middleware/authenticateToken');

const router = express.Router();

const requireSuperAdmin = (req, res, next) => {
    if (!req.user || req.user.role !== 'super-admin') {
        return res.status(403).json({ message: 'Forbidden: Super admin access required.' });
    }
    next();
};

router.use(authenticateToken, requireSuperAdmin);

let approvalColumnReady = false;
const ensureApprovalColumn = async () => {
    if (approvalColumnReady) return;
    try {
        const [columns] = await db.query("SHOW COLUMNS FROM users LIKE 'is_approved'");
        if (columns.length === 0) {
            await db.query("ALTER TABLE users ADD COLUMN is_approved TINYINT(1) NOT NULL DEFAULT 0");
            await db.query("UPDATE users SET is_approved = 1");
        }
        approvalColumnReady = true;
    } catch (error) {
        console.error('Admin ensure approval column error:', error);
        approvalColumnReady = true;
    }
};

router.get('/roles', async (_req, res) => {
    try {
        const [roles] = await db.query('SELECT id, name FROM roles ORDER BY name ASC');
        res.json(roles);
    } catch (error) {
        console.error('Admin roles fetch error:', error);
        res.status(500).json({ message: 'Server error' });
    }
});

router.get('/users', async (_req, res) => {
    try {
        await ensureApprovalColumn();
        const [users] = await db.query(
            `SELECT 
                u.id,
                u.username,
                u.avatar_url,
                u.display_name,
                u.is_approved,
                COALESCE(r.name, 'user') AS role
             FROM users u
             LEFT JOIN user_roles ur ON u.id = ur.user_id
             LEFT JOIN roles r ON ur.role_id = r.id
             ORDER BY u.username ASC`
        );
        res.json(users);
    } catch (error) {
        console.error('Admin users fetch error:', error);
        res.status(500).json({ message: 'Server error' });
    }
});

router.get('/pending-users', async (_req, res) => {
    try {
        await ensureApprovalColumn();
        const [pending] = await db.query(
            `SELECT id, username, display_name, avatar_url 
             FROM users 
             WHERE is_approved = 0
             ORDER BY id ASC`
        );
        res.json(pending);
    } catch (error) {
        console.error('Admin pending users fetch error:', error);
        res.status(500).json({ message: 'Server error' });
    }
});

router.post('/pending-users/:userId/approve', async (req, res) => {
    try {
        await ensureApprovalColumn();
        const { userId } = req.params;
        const [rows] = await db.query('SELECT is_approved FROM users WHERE id = ?', [userId]);
        if (rows.length === 0) return res.status(404).json({ message: 'User not found.' });
        if (rows[0].is_approved) return res.status(400).json({ message: 'User already approved.' });

        await db.query('UPDATE users SET is_approved = 1 WHERE id = ?', [userId]);
        res.json({ message: 'User approved successfully.' });
    } catch (error) {
        console.error('Admin approve user error:', error);
        res.status(500).json({ message: 'Server error' });
    }
});

router.delete('/pending-users/:userId', async (req, res) => {
    try {
        await ensureApprovalColumn();
        const { userId } = req.params;
        const [rows] = await db.query('SELECT is_approved FROM users WHERE id = ?', [userId]);
        if (rows.length === 0) return res.status(404).json({ message: 'User not found.' });
        if (rows[0].is_approved) return res.status(400).json({ message: 'Cannot reject an approved user.' });

        await db.query('DELETE FROM users WHERE id = ?', [userId]);
        res.json({ message: 'User registration rejected and removed.' });
    } catch (error) {
        console.error('Admin reject user error:', error);
        res.status(500).json({ message: 'Server error' });
    }
});

router.put('/users/:userId/role', async (req, res) => {
    try {
        const { userId } = req.params;
        const { role } = req.body;

        if (!role || typeof role !== 'string') {
            return res.status(400).json({ message: 'Role is required.' });
        }

        if (Number(userId) === req.user.id) {
            return res.status(400).json({ message: 'You cannot modify your own role.' });
        }

        const normalizedRole = role.toLowerCase();

        let roleId;
        const [existingRole] = await db.query('SELECT id FROM roles WHERE name = ?', [normalizedRole]);
        if (existingRole.length === 0) {
            const [insertRole] = await db.query('INSERT INTO roles (name) VALUES (?)', [normalizedRole]);
            roleId = insertRole.insertId;
        } else {
            roleId = existingRole[0].id;
        }

        await db.query(
            'INSERT INTO user_roles (user_id, role_id) VALUES (?, ?) ON DUPLICATE KEY UPDATE role_id = VALUES(role_id)',
            [userId, roleId]
        );

        res.json({ message: 'Role updated successfully.' });
    } catch (error) {
        console.error('Admin update role error:', error);
        res.status(500).json({ message: 'Server error' });
    }
});

module.exports = router;
