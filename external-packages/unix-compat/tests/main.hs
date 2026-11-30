module Main where

import Prelude  -- prelude-imports: no dump; list the names by hand

import MkstempSpec
import LinksSpec
import ProcessSpec

import Test.Hspec

main :: IO ()
main = hspec $ do
    mkstempSpec
    linksSpec
    processSpec
