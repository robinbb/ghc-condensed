{-# LANGUAGE TemplateHaskell #-}

module Ta where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

$(invisP (varT (mkName "_pat"))) = ()
