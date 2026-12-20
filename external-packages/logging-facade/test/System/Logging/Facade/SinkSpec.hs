module System.Logging.Facade.SinkSpec (main, spec) where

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

import           Helper

import           System.Logging.Facade
import           System.Logging.Facade.Types
import           System.Logging.Facade.Sink

main :: IO ()
main = hspec spec

spec :: Spec
spec = do
  describe "withLogSink" $ do
    it "sets the global log sink to specified value before running specified action" $ do
      (logRecords, spy) <- logSinkSpy
      withLogSink spy (info "some log message")
      logRecords `shouldReturn` [LogRecord INFO Nothing "some log message"]

    it "restores the original log sink when done" $ do
      (logRecords, spy) <- logSinkSpy
      setLogSink spy
      withLogSink (\_ -> return ()) (return ())
      info "some log message"
      logRecords `shouldReturn` [LogRecord INFO Nothing "some log message"]
