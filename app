<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Quick Note App</title>
  <style>
    body {
      font-family: system-ui, -apple-system, sans-serif;
      max-width: 600px;
      margin: 40px auto;
      padding: 0 16px;
      background: #f9fafb;
      color: #111827;
    }
    h1 {
      font-size: 1.5rem;
      margin-bottom: 16px;
    }
    .input-group {
      display: flex;
      gap: 8px;
      margin-bottom: 12px;
    }
    textarea {
      flex: 1;
      padding: 10px;
      font-size: 1rem;
      border: 1px solid #d1d5db;
      border-radius: 6px;
      resize: vertical;
      min-height: 60px;
    }
    button {
      padding: 10px 20px;
      font-size: 1rem;
      background: #2563eb;
      color: white;
      border: none;
      border-radius: 6px;
      cursor: pointer;
      align-self: flex-start;
    }
    button:hover {
      background: #1d4ed8;
    }
    #error-msg {
      color: #dc2626;
      font-size: 0.9rem;
      margin-bottom: 12px;
      min-height: 1.2em;
    }
    .note-card {
      background: white;
      border: 1px solid #e5e7eb;
      border-radius: 6px;
      padding: 12px 16px;
      margin-bottom: 10px;
      box-shadow: 0 1px 2px rgba(0, 0, 0, 0.04);
    }
    .note-text {
      white-space: pre-wrap;
      margin: 0 0 6px 0;
    }
    .note-time {
      font-size: 0.8rem;
      color: #6b7280;
    }
  </style>
</head>
<body>
  <h1>Quick Notes</h1>

  <div class="input-group">
    <textarea id="note-input" placeholder="Write a note..."></textarea>
    <button id="save-btn">Save</button>
  </div>
  <div id="error-msg"></div>

  <div id="notes-list"></div>

  <script>
    const noteInput = document.getElementById("note-input");
    const saveBtn = document.getElementById("save-btn");
    const errorMsg = document.getElementById("error-msg");
    const notesList = document.getElementById("notes-list");

    function renderNote(note, prepend = false) {
      const card = document.createElement("div");
      card.className = "note-card";

      const textEl = document.createElement("p");
      textEl.className = "note-text";
      textEl.textContent = note.text;

      const timeEl = document.createElement("div");
      timeEl.className = "note-time";
      timeEl.textContent = `Saved on ${note.created_at}`;

      card.appendChild(textEl);
      card.appendChild(timeEl);

      if (prepend) {
        notesList.prepend(card);
      } else {
        notesList.appendChild(card);
      }
    }

    async function loadNotes() {
      try {
        const res = await fetch("/notes");
        const notes = await res.json();
        notesList.innerHTML = "";
        notes.forEach((note) => renderNote(note, false));
      } catch (err) {
        errorMsg.textContent = "Failed to load notes.";
      }
    }

    async function saveNote() {
      errorMsg.textContent = "";
      const text = noteInput.value;

      try {
        const res = await fetch("/notes", {
          method: "POST",
          headers: { "Content-Type": "application/json" },
          body: JSON.stringify({ text })
        });

        const data = await res.json();

        if (!res.ok) {
          errorMsg.textContent = data.error || "Could not save note.";
          return;
        }

        noteInput.value = "";
        renderNote(data, true);
      } catch (err) {
        errorMsg.textContent = "Network error while saving note.";
      }
    }

    saveBtn.addEventListener("click", saveNote);
    window.addEventListener("DOMContentLoaded", loadNotes);
  </script>
</body>
</html>
