module Main where

import Data.List (all, and, concat, concatMap, elem, filter, foldl, foldl',
                  foldl1, foldr, foldr1, iterate, length, map, maximum,
                  notElem, null, replicate, splitAt, sum, take, takeWhile,
                  zip, zip3, (++))
import Data.Maybe (Maybe(Just, Nothing))
import Data.Tuple (fst, uncurry)
import Data.Bool (Bool(False, True), not, (&&))
import Data.Char (Char)
import Data.Function (flip, id, ($), (.))
import Data.Functor (Functor(fmap, (<$)), (<$>))
import Control.Monad (Monad(return, (>>=)))
import Control.Applicative (Applicative(pure, (<*), (<*>)))
import Data.Foldable (Foldable(foldMap))
import Data.Traversable (Traversable(sequenceA, traverse))
import Data.Eq (Eq((/=), (==)))
import Data.Ord (Ord(compare, (<), (<=), (>)))
import Data.Bounded (Bounded(maxBound))
import Data.Enum (Enum(toEnum))
import Data.Int (Int)
import Data.String (String)
import Text.Show (Show(show))
import System.IO (IO)
import Prelude (Floating(sqrt), Integral(div, mod),
                Num(negate, (*), (+), (-)), RealFrac(floor), error, even,
                fromIntegral, seq, (^))

import Data.List (nub, nubBy)
import Data.Containers.ListUtils
import Test.Tasty
import Test.Tasty.QuickCheck
import Test.QuickCheck.Function (apply)
import Test.QuickCheck.Poly (A, OrdA, B, OrdB, C)

main :: IO ()
main = defaultMain $ testGroup "listutils-properties"
         [ testProperty "nubOrd" prop_nubOrd
         , testProperty "nubOrdOn" prop_nubOrdOn
         , testProperty "nubOrdOn fusion" prop_nubOrdOnFusion
         , testProperty "nubInt" prop_nubInt
         , testProperty "nubIntOn" prop_nubIntOn
         , testProperty "nubIntOn fusion" prop_nubIntOnFusion
         ]


prop_nubOrd :: [OrdA] -> Property
prop_nubOrd xs = nubOrd xs === nub xs

prop_nubInt :: [Int] -> Property
prop_nubInt xs = nubInt xs === nub xs

prop_nubOrdOn :: Fun A OrdB -> [A] -> Property
prop_nubOrdOn f' xs =
  nubOrdOn f xs === nubBy (\x y -> f x == f y) xs
  where f = apply f'

prop_nubIntOn :: Fun A Int -> [A] -> Property
prop_nubIntOn f' xs =
  nubIntOn f xs === nubBy (\x y -> f x == f y) xs
  where f = apply f'

prop_nubOrdOnFusion :: Fun B C
                    -> Fun B OrdB
                    -> Fun A B
                    -> [A] -> Property
prop_nubOrdOnFusion f' g' h' xs =
  (map f . nubOrdOn g . map h $ xs)
    === (map f . nubBy (\x y -> g x == g y) . map h $ xs)
  where
    f = apply f'
    g = apply g'
    h = apply h'

prop_nubIntOnFusion :: Fun B C
                    -> Fun B Int
                    -> Fun A B
                    -> [A] -> Property
prop_nubIntOnFusion f' g' h' xs =
  (map f . nubIntOn g . map h $ xs)
    === (map f . nubBy (\x y -> g x == g y) . map h $ xs)
  where
    f = apply f'
    g = apply g'
    h = apply h'
