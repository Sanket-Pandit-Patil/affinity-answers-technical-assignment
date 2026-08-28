#!/usr/bin/env python3
"""
MDComputers Product Scraper
Author: Sanket Patil
Description: Extracts product details (Name and Selling Price) from MDComputers search results.
"""

import sys
import urllib.parse
import urllib.request
from bs4 import BeautifulSoup


def fetch_search_html(search_term: str) -> str:
    """
    Constructs search URL and retrieves HTML content from MDComputers.
    
    Args:
        search_term (str): Product search query.
        
    Returns:
        str: Raw HTML page content.
    """
    encoded_term = urllib.parse.quote(search_term.strip())
    url = f"https://mdcomputers.in/index.php?route=product/search&search={encoded_term}"

    # Custom User-Agent header to avoid HTTP 403 bot restriction
    headers = {
        'User-Agent': (
            'Mozilla/5.0 (Windows NT 10.0; Win64; x64) '
            'AppleWebKit/537.36 (KHTML, like Gecko) '
            'Chrome/120.0.0.0 Safari/537.36'
        ),
        'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
        'Accept-Language': 'en-US,en;q=0.5',
    }

    req = urllib.request.Request(url, headers=headers)
    try:
        with urllib.request.urlopen(req, timeout=15) as response:
            if response.status != 200:
                print(f"Error: Received HTTP status code {response.status}")
                return ""
            return response.read().decode('utf-8', errors='ignore')
    except urllib.error.HTTPError as e:
        print(f"HTTP Error occurred: {e.code} - {e.reason}")
        return ""
    except urllib.error.URLError as e:
        print(f"Network Error occurred: {e.reason}")
        return ""
    except Exception as e:
        print(f"An unexpected error occurred while fetching search page: {e}")
        return ""


def parse_products(html_content: str, search_term: str) -> list[dict[str, str]]:
    """
    Parses HTML content to extract product names and selling prices.
    
    Args:
        html_content (str): HTML string of search results page.
        search_term (str): Original search query to validate search page.
        
    Returns:
        list[dict[str, str]]: List of dictionaries containing 'name' and 'price'.
    """
    if not html_content:
        return []

    soup = BeautifulSoup(html_content, 'html.parser')

    # Verify if page is an active search results page
    title_text = soup.title.get_text(strip=True) if soup.title else ""
    h1_elem = soup.select_one('h1')
    h1_text = h1_elem.get_text(strip=True) if h1_elem else ""

    # If search term yielded no matching results, site falls back to home/hot selling page
    is_valid_search_page = "Search -" in title_text or "Search -" in h1_text
    if not is_valid_search_page:
        return []

    product_cards = soup.select('.product-grid-item')
    products = []

    for card in product_cards:
        # Extract product title
        title_a = card.select_one('.product-title a, h3.product-title a, .product-name a, h4 a, h3 a')
        if title_a:
            name = title_a.get_text(strip=True)
        else:
            img = card.select_one('img')
            name = img.get('alt', '').strip() if img else "N/A"

        if not name or name == "N/A":
            continue

        # Extract selling price (discounted ins price over strikethrough del price)
        price_ins = card.select_one('.price ins .amount, .price .ins .amount, ins .amount')
        if price_ins:
            price = price_ins.get_text(strip=True)
        else:
            # Fallback to direct price text if no discount element exists
            price_elem = card.select_one('.price .amount, .price')
            if price_elem:
                # Remove strikethrough price if present inside del tag
                for del_tag in price_elem.select('del, .del'):
                    del_tag.decompose()
                price = price_elem.get_text(strip=True)
            else:
                price = "N/A"

        products.append({
            'name': name,
            'price': price
        })

    return products


def display_products(products: list[dict[str, str]], search_term: str) -> None:
    """
    Prints extracted product information in a clean, readable tabular format.
    
    Args:
        products (list[dict[str, str]]): Extracted product list.
        search_term (str): User supplied search query.
    """
    print(f"\n Search Results for: '{search_term}'")
    print("=" * 80)

    if not products:
        print(f"No products found matching '{search_term}'.")
        print("=" * 80)
        return

    print(f"Total Products Found: {len(products)}\n")
    header = f"{'S.No':<6} | {'Product Name':<52} | {'Selling Price':<14}"
    print(header)
    print("-" * 80)

    for idx, prod in enumerate(products, 1):
        name = prod['name']
        # Truncate long product names for clean table display
        if len(name) > 50:
            display_name = name[:47] + "..."
        else:
            display_name = name
        price = prod['price']
        print(f"{idx:<6} | {display_name:<52} | {price:<14}")

    print("=" * 80 + "\n")


def main() -> None:
    # Ensure stdout handles UTF-8 (such as ₹ Indian Rupee symbol) on Windows consoles
    if sys.stdout.encoding and sys.stdout.encoding.lower() != 'utf-8':
        try:
            sys.stdout.reconfigure(encoding='utf-8')
        except Exception:
            pass

    # Accept search term from CLI argument or prompt interactively
    if len(sys.argv) > 1:
        search_term = " ".join(sys.argv[1:])
    else:
        try:
            search_term = input("Enter search term: ").strip()
        except (KeyboardInterrupt, EOFError):
            print("\nOperation cancelled by user.")
            sys.exit(0)

    if not search_term:
        print("Error: Search term cannot be empty.")
        sys.exit(1)

    print(f"\nFetching product details for: '{search_term}'...")
    html_content = fetch_search_html(search_term)
    products = parse_products(html_content, search_term)
    display_products(products, search_term)


if __name__ == "__main__":
    main()
