module Dummy2 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Distribution.TestSuite (Test)

tests :: IO [Test]
tests = return []
