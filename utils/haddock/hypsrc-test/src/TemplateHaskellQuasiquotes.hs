{-# LANGUAGE Haskell2010 #-}
{-# LANGUAGE TemplateHaskell #-}

module TemplateHaskellQuasiquotes where

import Prelude

import Language.Haskell.TH

aDecl :: DecsQ
aDecl = [d|
    bar :: $aType -> [ (Int, String) ]
    bar $aPattern = $anExpression
  |]

aPattern :: PatQ
aPattern = [p|
    [ _aCrazyLongVariableName
    , _unused
    , (_y, _z)
    , ( $aNumberPattern, "hello")
    ]
  |]

aNumberPattern :: PatQ
aNumberPattern = [p|
    _w@_v@4.5
  |]

anExpression, anExpression2 :: ExpQ
anExpression = [e|
    [ (1 + $anExpression2, "world") ]
  |]
anExpression2 = [| (1 + round pi) |]

aType :: TypeQ
aType = [t|
    [ (Double, String) ]
  |]

typedExpr1 :: Code Q ()
typedExpr1 = [|| () ||]

typedExpr :: Code Q ()
typedExpr = [|| const $$(typedExpr1) () ||]



