
class PipesGame {
    constructor(containerId, initialBoard) {
        this.container = document.getElementById(containerId);
        if (!this.container) {
            console.error(`Container with id "${containerId}" not found.`);
            return;
        }
        this.board = initialBoard.map(row => [...row]); // Deep copy
        this.rows = this.board.length;
        this.cols = this.board[0].length;

        // Define rotation cycles (clockwise)
        this.rotations = {
            // Straights
            "║": "═", "═": "║",
            // Corners
            "╔": "╗", "╗": "╝", "╝": "╚", "╚": "╔",
            // Ts
            "╠": "╦", "╦": "╣", "╣": "╩", "╩": "╠",
            // Ends
            "╥": "╡", "╡": "╨", "╨": "╞", "╞": "╥",
            // Wall/Empty
            "X": "X"
        };

        this.init();
    }

    init() {
        this.container.innerHTML = '';
        this.container.className = 'pipes-game-container';

        this.gridElement = document.createElement('div');
        this.gridElement.className = 'pipes-grid';
        this.gridElement.style.gridTemplateColumns = `repeat(${this.cols}, 1fr)`;

        this.container.appendChild(this.gridElement);
        this.render();
    }

    render() {
        this.gridElement.innerHTML = '';

        for (let r = 0; r < this.rows; r++) {
            for (let c = 0; c < this.cols; c++) {
                const cell = document.createElement('div');
                cell.className = 'pipe-tile';
                cell.textContent = this.board[r][c];
                cell.dataset.row = r;
                cell.dataset.col = c;

                cell.addEventListener('click', () => this.handleTileClick(r, c));

                this.gridElement.appendChild(cell);
            }
        }
    }

    handleTileClick(row, col) {
        const currentTile = this.board[row][col];
        const nextTile = this.rotations[currentTile];

        if (nextTile) {
            this.board[row][col] = nextTile;
            this.updateTile(row, col);
        }
    }

    updateTile(row, col) {
        // Find the specific cell and update it to avoid full re-render
        // Calculate index: row * cols + col
        const index = row * this.cols + col;
        const cell = this.gridElement.children[index];
        if (cell) {
            cell.textContent = this.board[row][col];
        }
    }

    getBoardState() {
        return this.board;
    }
}

// Export for usage if using modules, but for simple embed attach to window
window.PipesGame = PipesGame;
