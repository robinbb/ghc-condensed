{-# LANGUAGE TemplateHaskell #-}
module ExtraConstraintsWildcardInTypeSplice where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

metaType :: TypeQ
metaType = [t| _ => _ |]
