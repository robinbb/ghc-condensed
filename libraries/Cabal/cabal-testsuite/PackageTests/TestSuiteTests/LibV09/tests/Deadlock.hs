module Deadlock where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Distribution.TestSuite

import Lib

tests :: IO [Test]
tests = return  [nullt x | x <- [1 .. 1000]]
