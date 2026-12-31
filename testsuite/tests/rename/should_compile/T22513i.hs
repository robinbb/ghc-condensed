{-# LANGUAGE TemplateHaskell, QuasiQuotes #-}

module T22513i where

import Prelude

import Language.Haskell.TH

sp :: Q ()
sp =
    $(do
        _ <- reifyInstances ''Show [ VarT (mkName "id") ]
        [e| return () |])
_x = id  -- the import above is the test; an unused import is an error
