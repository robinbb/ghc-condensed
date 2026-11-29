{-# LANGUAGE TemplateHaskell #-}

module T25155 where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH (runIO)
import T25155_TH

$(runIO (foobar 7) >> pure [])
