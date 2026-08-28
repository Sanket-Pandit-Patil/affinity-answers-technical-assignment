#!/usr/bin/env python3
"""
MDComputers Product Scraper
Author: Sanket Patil
Description: Extracts product details (Name and Selling Price) from MDComputers search results.
"""

import sys
import urllib.parse
import urllib.request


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
