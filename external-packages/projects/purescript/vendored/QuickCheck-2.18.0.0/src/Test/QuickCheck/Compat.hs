-- This module provides tools to simplify compat code across different compiler and library versions
{-# LANGUAGE CPP #-}
module Test.QuickCheck.Compat where


import Data.Tuple



mkSolo :: a -> Solo a
mkSolo = MkSolo


