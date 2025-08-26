<script>
  import { onMount } from "svelte";

  let board = Array(9)
    .fill()
    .map(() => Array(9).fill(0));
  let solution = Array(9)
    .fill()
    .map(() => Array(9).fill(0));
  let initialBoard = Array(9)
    .fill()
    .map(() => Array(9).fill(0));
  let selectedCell = { row: -1, col: -1 };
  let gameWon = false;
  let difficulty = "medium";

  // Generate a valid Sudoku solution
  function generateSolution() {
    const newBoard = Array(9)
      .fill()
      .map(() => Array(9).fill(0));

    function isValid(board, row, col, num) {
      // Check row
      for (let x = 0; x < 9; x++) {
        if (board[row][x] === num) return false;
      }

      // Check column
      for (let x = 0; x < 9; x++) {
        if (board[x][col] === num) return false;
      }

      // Check 3x3 box
      const startRow = row - (row % 3);
      const startCol = col - (col % 3);
      for (let i = 0; i < 3; i++) {
        for (let j = 0; j < 3; j++) {
          if (board[i + startRow][j + startCol] === num) return false;
        }
      }
      return true;
    }

    function solve(board) {
      for (let row = 0; row < 9; row++) {
        for (let col = 0; col < 9; col++) {
          if (board[row][col] === 0) {
            const numbers = [1, 2, 3, 4, 5, 6, 7, 8, 9].sort(
              () => Math.random() - 0.5
            );
            for (let num of numbers) {
              if (isValid(board, row, col, num)) {
                board[row][col] = num;
                if (solve(board)) return true;
                board[row][col] = 0;
              }
            }
            return false;
          }
        }
      }
      return true;
    }

    solve(newBoard);
    return newBoard;
  }

  // Create puzzle by removing numbers
  function createPuzzle(solution, difficulty) {
    const puzzle = solution.map((row) => [...row]);
    const cellsToRemove = {
      easy: 40,
      medium: 50,
      hard: 60,
    }[difficulty];

    let removed = 0;
    while (removed < cellsToRemove) {
      const row = Math.floor(Math.random() * 9);
      const col = Math.floor(Math.random() * 9);
      if (puzzle[row][col] !== 0) {
        puzzle[row][col] = 0;
        removed++;
      }
    }
    return puzzle;
  }

  // Initialize new game
  function newGame() {
    solution = generateSolution();
    board = createPuzzle(solution, difficulty);
    initialBoard = board.map((row) => [...row]);
    selectedCell = { row: -1, col: -1 };
    gameWon = false;
  }

  // Handle cell selection
  function selectCell(row, col) {
    selectedCell = { row, col };
  }

  // Handle number input
  function handleInput(event, row, col) {
    if (initialBoard[row][col] !== 0) return; // Can't modify initial numbers

    const value = parseInt(event.target.value) || 0;
    if (value >= 0 && value <= 9) {
      board[row][col] = value;
      checkWin();
    }
  }

  // Check if game is won
  function checkWin() {
    for (let row = 0; row < 9; row++) {
      for (let col = 0; col < 9; col++) {
        if (board[row][col] !== solution[row][col]) {
          gameWon = false;
          return;
        }
      }
    }
    gameWon = true;
  }

  // Handle keyboard input
  function handleKeydown(event) {
    if (selectedCell.row === -1) return;

    const { row, col } = selectedCell;
    if (initialBoard[row][col] !== 0) return;

    if (event.key >= "1" && event.key <= "9") {
      board[row][col] = parseInt(event.key);
      checkWin();
    } else if (event.key === "Delete" || event.key === "Backspace") {
      board[row][col] = 0;
    }
  }

  // Get cell class for styling
  function getCellClass(row, col) {
    let classes = "cell";

    if (initialBoard[row][col] !== 0) classes += " initial";
    if (selectedCell.row === row && selectedCell.col === col)
      classes += " selected";
    if (row % 3 === 0 && row !== 0) classes += " top-border";
    if (col % 3 === 0 && col !== 0) classes += " left-border";

    return classes;
  }

  onMount(() => {
    newGame();
  });
</script>

<svelte:window on:keydown={handleKeydown} />

<div class="sudoku-container">
  <div class="controls">
    <label>
      Difficulty:
      <select bind:value={difficulty} on:change={newGame}>
        <option value="easy">Easy</option>
        <option value="medium">Medium</option>
        <option value="hard">Hard</option>
      </select>
    </label>
    <button on:click={newGame}>New Game</button>
  </div>

  {#if gameWon}
    <div class="win-message">🎉 Congratulations! You won! 🎉</div>
  {/if}

  <div class="board">
    {#each board as row, rowIndex}
      {#each row as cell, colIndex}
        <input
          type="text"
          class={getCellClass(rowIndex, colIndex)}
          value={cell || ""}
          maxlength="1"
          readonly={initialBoard[rowIndex][colIndex] !== 0}
          on:focus={() => selectCell(rowIndex, colIndex)}
          on:input={(e) => handleInput(e, rowIndex, colIndex)}
        />
      {/each}
    {/each}
  </div>

  <div class="instructions">
    <p>Click a cell and type a number (1-9), or use Delete to clear.</p>
    <p>Pre-filled numbers cannot be changed.</p>
  </div>
</div>

<style>
  .sudoku-container {
    display: flex;
    flex-direction: column;
    align-items: center;
    gap: 20px;
    padding: 20px;
  }

  .controls {
    display: flex;
    gap: 20px;
    align-items: center;
  }

  .controls label {
    display: flex;
    align-items: center;
    gap: 10px;
  }

  .controls select,
  .controls button {
    padding: 8px 16px;
    border-radius: 4px;
    border: 1px solid #ccc;
    background: white;
    cursor: pointer;
  }

  .controls button {
    background: #ff3e00;
    color: white;
    border: none;
  }

  .controls button:hover {
    background: #e63900;
  }

  .win-message {
    font-size: 1.5em;
    color: #4caf50;
    font-weight: bold;
    animation: pulse 2s infinite;
  }

  @keyframes pulse {
    0% {
      transform: scale(1);
    }
    50% {
      transform: scale(1.05);
    }
    100% {
      transform: scale(1);
    }
  }

  .board {
    display: grid;
    grid-template-columns: repeat(9, 1fr);
    grid-template-rows: repeat(9, 1fr);
    gap: 1px;
    border: 3px solid #333;
    background-color: #333;
    padding: 0;
  }

  .cell {
    width: 50px;
    height: 50px;
    text-align: center;
    font-size: 18px;
    font-weight: bold;
    border: 1px solid #ccc;
    background: white;
    outline: none;
    transition: all 0.2s;
  }

  .cell:focus {
    background: #e3f2fd;
    border-color: #2196f3;
    box-shadow: 0 0 0 2px rgba(33, 150, 243, 0.3);
  }

  .cell.selected {
    background: #e3f2fd;
    border-color: #2196f3;
  }

  .cell.initial {
    background: #f5f5f5;
    color: #333;
    font-weight: bold;
  }

  .cell.initial:focus {
    background: #f5f5f5;
    cursor: not-allowed;
  }

  .cell.top-border {
    border-top: 3px solid #333;
  }

  .cell.left-border {
    border-left: 3px solid #333;
  }

  .instructions {
    text-align: center;
    color: #666;
    font-size: 14px;
    max-width: 400px;
  }

  .instructions p {
    margin: 5px 0;
  }
</style>
