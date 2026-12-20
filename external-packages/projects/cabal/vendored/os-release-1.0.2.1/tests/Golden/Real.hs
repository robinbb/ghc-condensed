{-# LANGUAGE CPP #-}

module Golden.Real where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Data.String (fromString)
import Prelude (fromInteger, fromRational, negate)

import Data.List (all, and, any, break, concat, concatMap, cycle, drop,
                  dropWhile, elem, filter, foldl, foldl', foldl1, foldr,
                  foldr1, iterate, length, lines, lookup, map, maximum,
                  minimum, notElem, null, or, product, repeat, replicate,
                  reverse, scanl, scanl1, scanr, scanr1, span, splitAt, sum,
                  take, takeWhile, unlines, unwords, unzip, unzip3, words,
                  zip, zip3, zipWith, zipWith3, (++), (!!))
import Data.Maybe (Maybe(Just, Nothing), maybe)
import Data.Either (Either(Left, Right), either)
import Data.Tuple (curry, fst, snd, uncurry)
import Data.Bool (Bool(False, True), not, otherwise, (&&), (||))
import Data.Char (Char)
import Data.Function (const, flip, id, ($), (.))
import Data.Functor (Functor((<$), fmap), (<$>))
import Control.Monad (Monad((>>), (>>=), return), MonadFail(fail), mapM,
                      mapM_, sequence, sequence_, (=<<))
import Control.Applicative (Applicative((*>), (<*), (<*>), liftA2, pure))
import Data.Foldable (Foldable(foldMap))
import Data.Traversable (Traversable(sequenceA, traverse))
import Data.Eq (Eq((/=), (==)))
import Data.Ord (Ord((<), (<=), (>), (>=), compare, max, min),
                 Ordering(EQ, GT, LT))
import Data.Bounded (Bounded(maxBound, minBound))
import Data.Enum (Enum(enumFrom, enumFromThen, enumFromThenTo, enumFromTo,
                    fromEnum, pred, succ, toEnum))
import Data.Int (Int)
import Data.Word (Word)
import Data.String (String)
import Data.Ratio (Rational)
import Data.Semigroup (Semigroup((<>)))
import Data.Monoid (Monoid(mappend, mconcat, mempty))
import Text.Read (Read(readList, readsPrec), ReadS, lex, read, readParen,
                  reads)
import Text.Show (Show(show, showList, showsPrec), ShowS, showChar,
                  showParen, showString, shows)
import System.IO (FilePath, IO, appendFile, getChar, getContents, getLine,
                  interact, print, putChar, putStr, putStrLn, readFile,
                  readIO, readLn, writeFile)
import Prelude (Double, Float, Floating((**), acos, acosh, asin, asinh,
                  atan, atanh, cos, cosh, exp, log, logBase, pi, sin, sinh,
                  sqrt, tan, tanh), Fractional((/), fromRational, recip),
                IOError, Integer,
                Integral(div, divMod, mod, quot, quotRem, rem, toInteger),
                Num((*), (+), (-), abs, fromInteger, negate, signum),
                Real(toRational), RealFloat(atan2, decodeFloat, encodeFloat,
                  exponent, floatDigits, floatRadix, floatRange,
                  isDenormalized, isIEEE, isInfinite, isNaN, isNegativeZero,
                  scaleFloat, significand),
                RealFrac(ceiling, floor, properFraction, round, truncate),
                asTypeOf, error, errorWithoutStackTrace, even, fromIntegral,
                gcd, ioError, lcm, odd, realToFrac, seq, subtract,
                undefined, until, userError, ($!), (^), (^^), type (~))

import System.OsRelease

import System.FilePath
import Text.Pretty.Simple
import Test.Tasty
import Test.Tasty.Golden

import qualified Data.ByteString.Lazy          as B
import qualified Data.Text.Lazy                as L
import qualified Data.Text.Encoding            as E


goldenTests :: IO TestTree
goldenTests = do
  files <- findByExtension [".in"] (takeDirectory (__FILE__) </> "data")
  return $ testGroup
    "Parse os-release into OsRelease"
    (flip fmap files $ \file ->
      let out = replaceExtension file ".golden"
      in  goldenVsString (takeBaseName file) out (parse file)
    )
 where
  parse f = do
    c <- readFile f
    pure
      . B.fromStrict
      . E.encodeUtf8
      . L.toStrict
      . pShowNoColor
      . parseOsRelease'
      $ c
