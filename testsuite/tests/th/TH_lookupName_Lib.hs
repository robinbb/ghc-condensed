module TH_lookupName_Lib where

import Control.Monad (fail, (>>=))

import Data.Maybe (Maybe(Just))
import Data.String (String)

import Language.Haskell.TH

f :: String
f = "TH_lookupName_Lib.f"

lookup_f :: Q Exp
lookup_f = do { Just n <- lookupValueName "f"; varE n }
