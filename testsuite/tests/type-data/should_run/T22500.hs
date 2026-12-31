-- Check that a quoted data type declaration is printed correctly
{-# LANGUAGE TemplateHaskellQuotes, TypeData #-}

module Main where

import Prelude

import Language.Haskell.TH

main = putStrLn . pprint =<< runQ [d| type data Nat = Zero | Succ Nat |]
