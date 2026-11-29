"""今日头条 API 示例（Toutiao API in Python）。

  python main.py profile MS4wLjABAAAA3KU9ifwN12G41E6PJRpZgIfzVrXWQ4WPF66ns54c0uw                 # 用户资料 / profile
  python main.py posts MS4wLjABAAAA3KU9ifwN12G41E6PJRpZgIfzVrXWQ4WPF66ns54c0uw --out posts.csv   # 用户发文 / posts
  python main.py article https://www.toutiao.com/article/7450114952884503059/ --out article.json # 文章详情 / article
"""
import argparse

from everyinfra import fetch, report


def main():
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = p.add_subparsers(dest="cmd", required=True)
    pr = sub.add_parser("profile", help="用户资料 / user profile")
    pr.add_argument("user_id")
    po = sub.add_parser("posts", help="用户的发文 / a user's posts")
    po.add_argument("user_id")
    ar = sub.add_parser("article", help="文章详情 / one article")
    ar.add_argument("url")
    for x in (pr, po, ar):
        x.add_argument("--out", help="存成 .csv 或 .json / write .csv or .json")
    a = p.parse_args()

    if a.cmd == "profile":
        rows, charged = fetch("profile", {"user_id": a.user_id})
    elif a.cmd == "posts":
        rows, charged = fetch("user_posts", {"user_id": a.user_id})
    else:
        rows, charged = fetch("article", {"url": a.url})
    report(rows, charged, a.out)


if __name__ == "__main__":
    main()
