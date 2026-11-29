{-# LANGUAGE TemplateHaskell #-}

module T25473B where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH
import T25473A

$(runIO $ do
  _ <- mkJSBinOp (+)
  pure [])
