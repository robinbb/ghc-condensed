module Numbers(Number) where
import Prelude (fromRational)
import Data.Eq (Eq((/=), (==)))
import Data.Ord (Ord((<), (<=), (>)))
import Text.Read (Read(readsPrec))
import Text.Show (Show(showsPrec))
import Prelude (Float, Floating(sqrt, pi, exp, log, sin, cos, asin, acos, atan, sinh, cosh, asinh, acosh, atanh), Fractional((/)),
                Num(abs, fromInteger, negate, (*), (+), (-), signum))
import Prelude (error)
data Number = Tolerant Float
-- if you are not using the Chalmers Haskell B compiler then remove the @
{- Number is the same as Float except that Number uses a comparison
   tolerance eps.
-}
instance Eq Number where
        Tolerant a == Tolerant b        = abs(a-b) < eps
        Tolerant a /= Tolerant b        = abs(a-b) > eps
instance Ord Number where
        Tolerant a <= Tolerant b        = a-eps < b
        Tolerant a < Tolerant b         = a < b-eps
instance Num Number where
        Tolerant a + Tolerant b         = Tolerant (a+b)
        Tolerant a - Tolerant b         = Tolerant (a-b)
        Tolerant a * Tolerant b         = Tolerant (a*b)
        negate (Tolerant a)             = Tolerant (-a)
        fromInteger n                   = Tolerant (fromInteger n)
        abs = error "abs: not implemented"
        signum = error "signum: not implemented"
instance Fractional Number where
        Tolerant a / Tolerant b         = Tolerant (a/b)
        fromRational = error "fromRational: not implemented"
instance Floating Number where
        sqrt (Tolerant a)               = Tolerant (sqrt a)
        pi = error "pi: not implemented"
        exp = error "exp: not implemented"
        log = error "log: not implemented"
        sin = error "sin: not implemented"
        cos = error "cos: not implemented"
        asin = error "asin: not implemented"
        acos = error "acos: not implemented"
        atan = error "atan: not implemented"
        sinh = error "sinh: not implemented"
        cosh = error "cosh: not implemented"
        asinh = error "asinh: not implemented"
        acosh = error "acosh: not implemented"
        atanh = error "atanh: not implemented"
{- Allow both integral and floating denotations for numbers -}
instance Read Number where
        readsPrec p s = [(Tolerant n,t) | (n,t) <- readsPrec p s] -- ++
                        --[(Tolerant (fromInteger n),t) | (n,t) <- readsPrec p s]
instance Show Number where
        showsPrec p (Tolerant x) = showsPrec p x
eps     = 0.0001 :: Float
