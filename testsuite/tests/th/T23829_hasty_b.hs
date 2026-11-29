{-# LANGUAGE TemplateHaskellQuotes, TypeApplications #-}
module Main (main) where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH
import Data.Proxy

hasty :: IO Type
hasty = [t| forall (ty :: TypeQ). Proxy $ty |]

main :: IO ()
main = hasty >>= print
