{-# LANGUAGE TemplateHaskell, QuasiQuotes #-}

module T22513i where

import Control.Monad ((>>=))

import Control.Monad (Monad(return))
import Text.Show (Show)
import Prelude (id)  -- in scope on purpose: the warning below is about it

import Language.Haskell.TH

sp :: Q ()
sp =
    $(do
        instances <- reifyInstances ''Show [ VarT (mkName "id") ]
        [e| return () |])
_x = id  -- the import above is the test; an unused import is an error
