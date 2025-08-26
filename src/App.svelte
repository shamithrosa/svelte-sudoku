<script>
  import Sudoku from "./Sudoku.svelte";
</script>

<main>
  <h1>Svelte Sudoku Game</h1>
  <Sudoku />
</main>

<style>
  main {
    text-align: center;
    padding: 1em;
    max-width: 240px;
    margin: 0 auto;
    min-width: 600px;
  }

  h1 {
    color: #ff3e00;
    text-transform: uppercase;
    font-size: 2em;
    font-weight: 100;
    margin-bottom: 2em;
  }
</style>
