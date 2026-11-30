module Main (main) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Test.DocTest

-- Silence -Wunused-packages:
import Prettyprinter   ()
import Test.QuickCheck ()

main :: IO ()
main = doctest [ "src" , "-Imisc"]
