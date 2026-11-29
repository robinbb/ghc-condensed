{-# LANGUAGE TemplateHaskell #-}
{-# LANGUAGE NamedWildCards #-}
module NamedWildcardInTypeSplice where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH

metaType :: TypeQ
metaType = [t| _a -> _a |]
