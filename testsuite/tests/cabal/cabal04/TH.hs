{-# LANGUAGE TemplateHaskell #-}
module TH where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

spliceMe = [| (\xs -> tail xs ++ init xs) |]
