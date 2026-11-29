{-# LANGUAGE TemplateHaskell #-}
module T12788 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH
import T12788_Lib

data Bad = Bad { _bad :: String } deriving (Eq, Ord, Show)

$(deriveJSON defaultOptions{} ''Bad)
