{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE TemplateHaskell #-}
module TemplateHaskellSplices where


import Prelude

import TemplateHaskellQuasiquotes

$(aDecl)

foo = id $(anExpression2)

pat $(aPattern) = ()
pat _ = error "pat: unexpected argument"

qux = id $$(typedExpr)
