module Specs.Megaparsec where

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

import           System.OsRelease

import           Data.Either
import           Data.Void
import           Test.Hspec
import           Test.Hspec.Megaparsec

import qualified Text.Megaparsec               as MP


megaparsecSpec :: Spec
megaparsecSpec = do
  describe "parseAssignment" $ do
    it "parses simple value" $ shouldParse' "foo=bar" ("foo", "bar")
    it "parses single quoted value" $ shouldParse' "foo='bar'" ("foo", "bar")
    it "parses double quoted value" $ shouldParse' "foo=\"bar\"" ("foo", "bar")

    it "parses _ var" $ shouldParse' "f_x=''" ("f_x", "")

    -- this is not valid per spec, but many files do this
    it "parses ._- in unquoted assignment"
      $ shouldParse' "VERSION_ID=bar-1.9_rc2" ("VERSION_ID", "bar-1.9_rc2")

    it "parses quoted space" $ shouldParse' "f='a b'" ("f", "a b")
    it "parses quoted -" $ shouldParse' "f='a-b'" ("f", "a-b")

    it "parses special \\" $ shouldParse' "foo='ba\\\\r'" ("foo", "ba\\r")
    it "parses special `" $ shouldParse' "foo='ba\\`r'" ("foo", "ba`r")
    it "parses special '" $ shouldParse' "foo='ba\\'r'" ("foo", "ba'r")
    it "parses special $" $ shouldParse' "foo='ba\\$r'" ("foo", "ba$r")
    it "parses special \"" $ shouldParse' "foo=\"ba\\\"r\"" ("foo", "ba\"r")

    it "parses empty val noquotes" $ shouldParse' "foo=" ("foo", "")
    it "parses empty val quote \"" $ shouldParse' "foo=\"\"" ("foo", "")
    it "parses empty val quote '" $ shouldParse' "foo=''" ("foo", "")

    it "breaks on comments" $ shouldFail' "# foo=\"bar'"
    it "breaks on misquoting 1" $ shouldFail' "foo=\"bar'"
    it "breaks on misquoting 2" $ shouldFail' "foo='bar\""
    it "breaks on unquoted $" $ shouldFail' "foo='ba$r'"
    it "breaks on unquoted `" $ shouldFail' "foo='ba`r'"
    it "breaks on unquoted \"" $ shouldFail' "foo=\"ba\"r\""
    it "breaks on unquoted '" $ shouldFail' "foo='ba'r'"
    it "breaks on unquoted \\" $ shouldFail' "foo='ba\\r'"
    it "breaks on unquoted val with space" $ shouldFail' "foo=ba r"
    it "breaks on unquoted val with ;" $ shouldFail' "foo=ba;r"
    it "breaks on unquoted val with \\" $ shouldFail' "foo=ba\\r"
    it "breaks on trailing NL" $ shouldFail' "foo=bar\n"


  describe "parseAssignments" $ do
    it "parses simple values" $ shouldParseMany "foo=bar" [("foo", "bar")]

    it "parses multiple values"
      $ shouldParseMany "foo=bar\nbar=baz" [("foo", "bar"), ("bar", "baz")]
    it "parses multiple values with comments" $ shouldParseMany
      "foo=bar\n# comment\nbar=baz"
      [("foo", "bar"), ("bar", "baz")]

    it "parses gracefully" $ shouldParseMany "foo=bar\nbar=baz\"" [("foo", "bar")]

    it "parses empty files" $ shouldParseMany "" []
    it "parses empty files with newlines" $ shouldParseMany "\n\n" []
    it "parses empty files with newlines and comments"
      $ shouldParseMany "\n\n#\n" []

    it "parses comments with leading spaces" $ shouldParseMany "  #" []

parse :: String -> Either (MP.ParseErrorBundle String Void) (String, String)
parse = MP.parse (parseAssignment <* MP.eof) ""

shouldParse' :: String -> (String, String) -> Expectation
shouldParse' s s' = parse s `shouldParse` s'

shouldFail' :: String -> Expectation
shouldFail' s = parse `shouldFailOn` s

parseMany :: String
          -> Either (MP.ParseErrorBundle String Void) [(String, String)]
parseMany = fmap rights . MP.parse parseAssignments ""

shouldParseMany :: String -> [(String, String)] -> Expectation
shouldParseMany s s' = parseMany s `shouldParse` s'

shouldFailMany :: String -> Expectation
shouldFailMany s = parseMany `shouldFailOn` s
