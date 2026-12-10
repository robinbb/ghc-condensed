{-# LANGUAGE PatternSynonyms #-}
{-# LANGUAGE TypeApplications #-}
{-# LANGUAGE ViewPatterns #-}

module Main where

import Control.Monad ((>>))

import Data.Int (Int)
import Data.String (String)
import Text.Read (Read, read)
import System.IO (print)

pattern Bi{a, b} = (a, b)
-- Bi covers every pair; the pragma says so, since a record update that
-- may fail is an error in this compiler
{-# COMPLETE Bi #-}

foo = ("a","b")

pattern ReadP :: Read a => a -> String
pattern ReadP {readp} <- (read -> readp)

main = do
  print foo
  print (a foo)
  print (b foo)
  print (foo {a = "c"})
  print (foo {a = "fst", b = "snd"})

  print (readp @Int "5")
