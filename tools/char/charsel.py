"""Kaunsa character banana hai: env CHAR (default "character" = Squeezy Man).
   CHAR=character_strongman python build.py ...   -> Strongman"""
import importlib, os
C = importlib.import_module(os.environ.get("CHAR", "character"))
