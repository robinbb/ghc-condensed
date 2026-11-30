{-# LANGUAGE TemplateHaskell #-}

module ShouldFail where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Control.Monad (Monad(return))

import Language.Haskell.TH

$(return [FunD (mkName "foo") [Clause [] (GuardedB []) []]])
