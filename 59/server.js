import express from 'express';
import { DatabaseSync } from 'node:sqlite';

const db = new DatabaseSync('./items.db');

const app = express();
app.use(express.json());

const parsePositiveId = (rawId) => {
  if (!/^\d+$/.test(rawId)) return null;
  const id = Number(rawId);
  return id > 0 ? id : null;
};

app.get('/api/items', (req, res) => {
  const items = db.prepare('SELECT id, name FROM items ORDER BY id').all();
  res.json(items);
});

app.get('/api/items/:id', (req, res) => {
  const id = parsePositiveId(req.params.id);
  if (id === null) {
    return res.status(400).json({ error: 'Invalid id' });
  }
  const item = db.prepare('SELECT id, name FROM items WHERE id = ?').get(id);
  if (!item) {
    return res.status(404).json({ error: 'Item not found' });
  }
  res.json(item);
});

app.post('/api/items', (req, res) => {
  const name = req.body && typeof req.body.name === 'string' ? req.body.name.trim() : '';
  if (!name) {
    return res.status(400).json({ error: 'name is required' });
  }
  const result = db.prepare('INSERT INTO items (name) VALUES (?)').run(name);
  const item = db
    .prepare('SELECT id, name FROM items WHERE id = ?')
    .get(result.lastInsertRowid);
  res.status(201).json(item);
});

app.put('/api/items/:id', (req, res) => {
  const id = parsePositiveId(req.params.id);
  if (id === null) {
    return res.status(400).json({ error: 'Invalid id' });
  }
  const name = req.body && typeof req.body.name === 'string' ? req.body.name.trim() : '';
  if (!name) {
    return res.status(400).json({ error: 'name is required' });
  }
  const result = db.prepare('UPDATE items SET name = ? WHERE id = ?').run(name, id);
  if (result.changes === 0) {
    return res.status(404).json({ error: 'Item not found' });
  }
  const item = db.prepare('SELECT id, name FROM items WHERE id = ?').get(id);
  res.json(item);
});

app.delete('/api/items/:id', (req, res) => {
  const id = parsePositiveId(req.params.id);
  if (id === null) {
    return res.status(400).json({ error: 'Invalid id' });
  }
  const result = db.prepare('DELETE FROM items WHERE id = ?').run(id);
  if (result.changes === 0) {
    return res.status(404).json({ error: 'Item not found' });
  }
  res.json({ message: 'deleted', id });
});

const PORT = 3001;
app.listen(PORT, () => {
  console.log(`Server running at http://localhost:${PORT}`);
});
