-- !!! this module supposedly includes one of each Haskell construct
{-# LANGUAGE GHC2021 #-}

-- HsImpExp stuff

module OneOfEverything (
        fixn,
        FooData,
        FooDataB(..),
        FooDataC( .. ),
        Tree(Leaf, Branch),
        EqClass(..),
        OrdClass(orda, ordb),
        module OneC ,
        module OneOfEverything
    ) where

import Prelude
import System.IO ( putStr )
import System.Environment hiding ( getArgs )
import Control.Monad

-- HsDecls stuff

infix   6 `fixn`
infixl  7 +#
infixr  8 `fixr`

fixn x _y = x
fixl x _y = x
fixr x _y = x

type Pair a b = (a, b)

data FooData = FooCon Int

data FooDataB = FooConB Double

data Tree a = Leaf a | Branch (Leaf a) (Leaf a)

class (Eq a) => EqClass a where
    eqc :: a -> Char
    eqc _x = '?'

class (Ord a) => OrdClass a where
    orda :: a -> Char
    ordb :: a -> Char
    ordc :: a -> Char

instance (Eq a) => EqClass (Tree a) where
    eqc _x = 'a'

default (Integer, Rational)

-- GHC.Hs.Binds stuff

singlebind x = x

bindwith :: (OrdClass a, OrdClass b) => a -> b -> b
bindwith _a b = b

reca a = recb a
recb a = reca a

(~(p,q,r)) | nullity q  = p
           | nullity r  = p
           | otherwise  = p
           where
            nullity = null

-- HsMatches stuff

mat a b c d | foof a b = d
            | foof a c = d
            | foof b c = d
            where
                foof u v = u == v

-- HsExpr stuff
expr a b c _d
  = a
  + (:) a b
  + (a : b)
  + (1 - 'c' - "abc" - 1.293)
  + ( \ x _y _z -> x ) 42
  + (9 *)
  + (* 8)
  + (case x of
        [] | isNull x   -> 99
           | otherwise  -> 98
           | True       -> 97
           where
             isNull _x = False
    )
  + [ z | z <- c, isSpace z ]
  + let y = foo
    in  y
  + [1,2,3,4]
  + (4,3,2,1)
  + (4 :: Num a => a)
  + (if 42 == 42.0 then 1 else 4)
  + [1..]
  + [2,4..]
  + [3..5]
  + [4,8..999]

-- HsPat stuff
f _ _x 1 1.93 'c' "dog" ~y (Foo _a _b) (_c `Bar` _d) [1,2] (3,4) = y

-- HsLit stuff -- done above

-- HsTypes stuff
g :: (Num a, Eq b) => Foo a -> [b] -> (a,a,a) -> b
g _x y _z = y
