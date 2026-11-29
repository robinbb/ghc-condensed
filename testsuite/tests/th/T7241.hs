{-# LANGUAGE TemplateHaskell #-}

module T7241 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

$(newName "Foo" >>= \o -> return [DataD [] o [] Nothing [RecC o []] []])
