import argparse
import asyncio
import time
from playwright.async_api import async_playwright
import json
import re


async def extract_puzzle_state(size=10, headless=True):
    async with async_playwright() as p:
        browser = await p.chromium.launch(headless=headless)  # Set to True for headless mode
        page = await browser.new_page()

        try:
            await page.goto(f'https://www.puzzle-pipes.com/?size={size}&robot=true')
            await page.wait_for_timeout(20)

            visual_elements = await page.evaluate('''
                () => {
                    const pipes = document.querySelectorAll('.cell, [class*="cell"]');

                    return {
                        pipes: Array.from(pipes).map(el => el.className)
                    };
                }
            ''')

            await page.wait_for_timeout(20)
            
            return visual_elements

        except Exception as e:
            print(f"Error occurred: {e}")

        finally:
            await browser.close()


def obtain_puzzle(size=10):
    puzzle_ve = asyncio.run(extract_puzzle_state(size))
    cells = puzzle_ve['pipes']
    regex = r"cell selectable pipe(\d+) ."
    return [re.match(regex, x).group(1) for x in cells]

if __name__ == "__main__":
    parser = argparse.ArgumentParser("Pipes puzzle scraper")
    parser.add_argument("path", help="Path to save the puzzle")
    parser.add_argument("size", help="Size of the puzzle (4 = 15x15, 7=daily, 17=daily_wrapped)")
    args = parser.parse_args()
    
    puzzle = obtain_puzzle(args.size)

    with open(args.path, "w") as f:
        for el in puzzle:
            f.write(str(el) + "\n")
