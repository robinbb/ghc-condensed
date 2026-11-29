{-# LANGUAGE TemplateHaskell #-}
module T24572c where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH


$(pure
  [ DataD [] (mkName "D") [] Nothing [NormalC (mkName "->") []] []])
