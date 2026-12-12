{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE RecordWildCards #-}

-- typechecking goes really fast if you uncomment this line

-- {-# OPTIONS_GHC -fmax-valid-hole-fits=0 #-}

module SlowTypecheck where

import Data.Int (Int)

import Language.Haskell.Syntax.Expr
import GHC (GhcPs)
import Prelude (error)
import Data.String (fromString)

testMe :: HsExpr GhcPs -> Int
testMe (HsVar _a _b) = _
testMe (HsHole _a) = _
testMe (HsOverLabel _xol _m_ip) = _
testMe (HsIPVar _xv _hin) = _
testMe (HsOverLit _xole _hol) = _
testMe (HsLit _xle _hl) = _
testMe (HsLam _xlc _lc_variant _mg) = _
testMe (HsApp _xa _gl _gl') = _
testMe (HsAppType _xate _gl _hwcb) = _
testMe (OpApp _xoa _gl _gl' _gl2) = _
testMe (NegApp _xna _gl _se) = _
testMe (HsPar _xp _ab) = _
testMe (SectionL _xsl _gl _gl') = _
testMe (SectionR _xsr _gl _gl') = _
testMe (ExplicitTuple _xet _gls _box) = _
testMe (ExplicitSum _xes _n _i _gl) = _
testMe (HsCase _xc _gl _mg) = _
testMe (HsIf _xi _m_se _gl _gl' ) = _
testMe (HsMultiIf _xmi _gls) = _
testMe (HsLet _xl _gl _gl') = _
testMe (HsDo _xd _hsc _gl) = _
testMe (ExplicitList _xel _m_se) = _
testMe (RecordCon _xrc _gl _hrf) = _
testMe (RecordUpd _xru _gl _gls) = _
testMe (ExprWithTySig _xewts _gl _hwcb) = _
testMe (ArithSeq _xas _m_se _asi) = _
testMe (HsTypedBracket _xb _hb) = _
testMe (HsUntypedBracket _xb _hb) = _
testMe (HsTypedSplice _xs _hs) = _
testMe (HsUntypedSplice _xs _hs) = _
testMe (HsStatic _xs _gl) = _
testMe _ = error "testMe: unexpected argument"
