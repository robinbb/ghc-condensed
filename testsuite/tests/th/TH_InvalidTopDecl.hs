{-# LANGUAGE TemplateHaskell #-}
module TH_InvalidTopDecl where

import Prelude  -- prelude-imports: no dump; list the names by hand

import Language.Haskell.TH.Syntax

$(do decls <- [d| data Foo |]   -- #10853
     addTopDecls decls
     return [])
