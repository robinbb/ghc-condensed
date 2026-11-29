{-# LANGUAGE TemplateHaskell #-}

module TH_cvt_InvalidCCallImpent where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

$(return [ForeignD (ImportF CCall Safe "foo bar baz"
    (mkName "myFun") (ConT (mkName "T")))])
