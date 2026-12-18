module BasicNumber (BasicNumber (..), makeReal, makeRational, RealT{-partain-}) where

import Data.List (drop, iterate, length, map, span, take, (++))
import Data.Bool (Bool(False, True), (&&))
import Data.Eq (Eq((/=), (==)))
import Data.Ord (Ord((<), (<=), (>=)))
import Data.Enum (Enum(enumFrom, enumFromThen, toEnum, fromEnum))
import Text.Read (Read(readsPrec))
import Text.Show (Show(show, showsPrec), shows)
import Prelude (Floating(acos, acosh, asin, asinh, atan, atanh, cos, cosh,
                  exp, log, pi, sin, sinh, sqrt),
                Fractional(fromRational, (/)), Integer,
                Num(abs, fromInteger, negate, signum, (*), (+), (-)),
                Real(toRational), error)

import RealM
import Data.Ratio

data BasicNumber = BasIntegerC Integer
                 | BasRationalC Rational
                 | BasRealC RealT
     deriving ()


makeReal (a@(BasRealC _)) = a
makeReal (BasRationalC a) = if (numerator a) == 0
                            then BasRealC (int2Real 0)
                            else BasRealC (divReal (int2Real (numerator a))
                                                   (int2Real (denominator a)))
makeReal (BasIntegerC a)  = BasRealC (int2Real a)
-------------------------------------------------------------------------------

makeRational (a@(BasRationalC _)) = a
makeRational (BasIntegerC a)      = BasRationalC (a % 1)
makeRational _ = error "makeRational: unexpected argument"
-------------------------------------------------------------------------------

instance Eq BasicNumber where

    (BasRealC _) == _                    = error "(==) : Real Numbers cannot\
                                                  \ be compared"
    _ == (BasRealC _)                    = error "(==) : Real Numbers cannot\
                                                  \ be compared"
    (BasRationalC a) == (BasRationalC b) = a == b
    (BasRationalC a) == (BasIntegerC b)  = a == (b % 1)
    (BasIntegerC a) == (BasRationalC b)  = (a % 1) == b
    (BasIntegerC a) == (BasIntegerC b)   = a == b
-------------------------------------------------------------------------------

instance Ord BasicNumber where

    (BasRealC _) < _                    = error "(<) : Real Numbers cannot\
                                                 \ be compared"
    _ < (BasRealC _)                    = error "(==) : Real Numbers cannot\
                                                 \ be compared"
    (BasRationalC a) < (BasRationalC b) = a < b
    (BasRationalC a) < (BasIntegerC b)  = a < (b % 1)
    (BasIntegerC a) < (BasRationalC b)  = (a % 1) < b
    (BasIntegerC a) < (BasIntegerC b)   = a < b
    ---------------------------------------------------------------------------

    (BasRealC _) <= _                    = error "(<=) : Real Numbers cannot\
                                                  \ be compared"
    _ <= (BasRealC _)                    = error "(<=) : Real Numbers cannot\
                                                  \ be compared"
    (BasRationalC a) <= (BasRationalC b) = a <= b
    (BasRationalC a) <= (BasIntegerC b)  = a <= (b % 1)
    (BasIntegerC a) <= (BasRationalC b)  = (a % 1) <= b
    (BasIntegerC a) <= (BasIntegerC b)   = a <= b
-------------------------------------------------------------------------------

instance Num BasicNumber where

    (BasRealC a) + b                  = BasRealC (addReal a c)
                                        where
                                          c = case makeReal b of { BasRealC c4 -> c4; _ -> error "_: unexpected value" }
    a + (BasRealC b)                  = BasRealC (addReal c b)
                                        where
                                          c = case makeReal a of { BasRealC c5 -> c5; _ -> error "a: unexpected value" }
    (BasRationalC a) + b              = BasRationalC (a + c)
                                        where
                                          c = case makeRational b of { BasRationalC c6 -> c6; _ -> error "a: unexpected value" }
    a + (BasRationalC b)              = BasRationalC (c + b)
                                        where
                                          c = case makeRational a of { BasRationalC c7 -> c7; _ -> error "a: unexpected value" }
    (BasIntegerC a) + (BasIntegerC b) = BasIntegerC (a + b)
    ---------------------------------------------------------------------------

    (BasRealC a) - b                  = BasRealC (subReal a c)
                                        where
                                          c = case makeReal b of { BasRealC c8 -> c8; _ -> error "a: unexpected value" }
    a - (BasRealC b)                  = BasRealC (subReal c b)
                                        where
                                          c = case makeReal a of { BasRealC c9 -> c9; _ -> error "a: unexpected value" }
    (BasRationalC a) - b              = BasRationalC (a - c)
                                        where
                                          c = case makeRational b of { BasRationalC c10 -> c10; _ -> error "a: unexpected value" }
    a - (BasRationalC b)              = BasRationalC (c - b)
                                        where
                                          c = case makeRational a of { BasRationalC c' -> c'; _ -> error "a: unexpected value" }
    (BasIntegerC a) - (BasIntegerC b) = BasIntegerC (a - b)
    ---------------------------------------------------------------------------

    negate a = (BasIntegerC 0) - a
    ---------------------------------------------------------------------------

    (BasRealC a) * b                  = BasRealC (mulReal a c)
                                        where
                                          c = case makeReal b of { BasRealC c'' -> c''; _ -> error "negate: unexpected value" }
    a * (BasRealC b)                  = BasRealC (mulReal c b)
                                        where
                                          c = case makeReal a of { BasRealC c1 -> c1; _ -> error "a: unexpected value" }
    (BasRationalC a) * b              = BasRationalC (a * c)
                                        where
                                          c = case makeRational b of { BasRationalC c2 -> c2; _ -> error "a: unexpected value" }
    a * (BasRationalC b)              = BasRationalC (c * b)
                                        where
                                          c = case makeRational a of { BasRationalC c3 -> c3; _ -> error "a: unexpected value" }
    (BasIntegerC a) * (BasIntegerC b) = BasIntegerC (a * b)
    ---------------------------------------------------------------------------

    abs (BasRealC _)     = error "abs : Operation not defined on reals"
    abs (BasRationalC a) = BasRationalC (abs a)
    abs (BasIntegerC a)  = BasIntegerC (abs a)
    ---------------------------------------------------------------------------

    signum (BasRealC _)     = error "signum : Operation not defined on reals"
    signum (BasRationalC a) = BasRationalC (signum a)
    signum (BasIntegerC a)  = BasIntegerC (signum a)
    ---------------------------------------------------------------------------

    fromInteger n = BasIntegerC n
-------------------------------------------------------------------------------

instance Enum BasicNumber where
    enumFrom n       = iterate (+1) n
    enumFromThen n m = iterate (+(m-n)) n
    toEnum = error "toEnum: not implemented"
    fromEnum = error "fromEnum: not implemented"

instance Real BasicNumber where

    toRational (BasRealC _)     = error "toRational : Real cannot be coerced\
                                         \ to rational"
    toRational (BasRationalC a) = a
    toRational (BasIntegerC a)  = a % 1
-------------------------------------------------------------------------------

instance Fractional BasicNumber where

    (BasRealC a) / b                  = BasRealC (divReal a c)
                                        where
                                          c = case makeReal b of { BasRealC c' -> c'; _ -> error "toRational: unexpected value" }
    a / (BasRealC b)                  = BasRealC (divReal c b)
                                        where
                                          c = case makeReal a of { BasRealC c'' -> c''; _ -> error "a: unexpected value" }
    (BasRationalC a) / b              = BasRationalC (a / c)
                                        where
                                          c = case makeRational b of { BasRationalC c1 -> c1; _ -> error "a: unexpected value" }
    a / (BasRationalC b)              = BasRationalC (c / b)
                                        where
                                          c = case makeRational a of { BasRationalC c2 -> c2; _ -> error "a: unexpected value" }
    (BasIntegerC a) / (BasIntegerC b) = BasRationalC (a % b)
    ---------------------------------------------------------------------------

    fromRational a = BasRationalC a
-------------------------------------------------------------------------------

instance Floating BasicNumber where

    sqrt a   = BasRealC (sqrtReal b)
               where
                 b = case makeReal a of { BasRealC b' -> b'; _ -> error "sqrt: unexpected value" }
    ---------------------------------------------------------------------------

    pi       = error "pi : Not yet implemented"
    exp      = error "exp : Not yet implemented"
    log      = error "log : Not yet implemented"
    sin      = error "sin : Not yet implemented"
    cos      = error "cos : Not yet implemented"
    asin     = error "asin : Not yet implemented"
    acos     = error "acos : Not yet implemented"
    atan     = error "atan : Not yet implemented"
    sinh     = error "sinh : Not yet implemented"
    cosh     = error "cosh : Not yet implemented"
    asinh    = error "asinh : Not yet implemented"
    acosh    = error "acosh : Not yet implemented"
    atanh    = error "atanh : Not yet implemented"
-------------------------------------------------------------------------------

instance Show BasicNumber where

    showsPrec _ (BasRealC x) s  = intPart ++ "." ++ fracPart ++ s
                                where
                                  evalX = show (evalReal x (-10))
                                  lenBeforeDecimal = (length evalX) - 10
                                  intPart = if lenBeforeDecimal <= 0
                                            then "0"
                                            else take lenBeforeDecimal
                                                      evalX
                                  fracPart = if lenBeforeDecimal < 0
                                             then (pad (- lenBeforeDecimal)
                                                       '0') ++
                                                  evalX
                                             else drop lenBeforeDecimal
                                                       evalX

                                  pad 0 _     = []
                                  --WAS:pad (n+1) a = a:(pad n a)
                                  pad n a = a:(pad (n-1) a)
    showsPrec _ (BasRationalC x) s = shows x s
    showsPrec _ (BasIntegerC x) s  = shows x s
    ---------------------------------------------------------------------------
instance Read BasicNumber where

    readsPrec p s = if allZeros frac
                    then map int2BasNum (readsPrec p int)
                    else map rat2BasNum (readsPrec p s)
                    where
                      (int, frac) = span (\c -> c /= '.') s

                      allZeros ""                                = True
                      allZeros (c:_) | (c >= '1') && (c <= '9') = False
                      allZeros (_:fs)                            = allZeros fs

                      int2BasNum (num, s') = (BasIntegerC num, s')
                      rat2BasNum (num, s'') = (BasRationalC
                                               (approxRational num 0), s'')
-------------------------------------------------------------------------------

