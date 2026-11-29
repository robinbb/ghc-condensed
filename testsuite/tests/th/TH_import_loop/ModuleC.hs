
module ModuleC where

import Control.Monad (Monad(return))

import Language.Haskell.TH

import {-# SOURCE #-} ModuleA

nothing = return [] :: Q [Dec]

