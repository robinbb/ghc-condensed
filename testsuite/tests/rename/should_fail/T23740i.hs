{-# LANGUAGE TemplateHaskell, QuasiQuotes #-}
{-# LANGUAGE RequiredTypeArguments #-}

module T23740i where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

sp :: Q ()
sp =
    $(do
        instances <- reifyInstances ''Show [ VarT (mkName "id") ]
        [e| return () |])