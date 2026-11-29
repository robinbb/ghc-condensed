{-# LANGUAGE TemplateHaskell #-}

module THPutDocExternal where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH
import THPutDocExternalA

putDoc (DeclDoc 'f) "Hello world" >> pure []
