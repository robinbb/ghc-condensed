{-# LANGUAGE TemplateHaskell #-}

module ShouldFail where

import Control.Monad (Monad(return))

import Language.Haskell.TH

$(return [FunD (mkName "foo") [Clause [] (GuardedB []) []]])
