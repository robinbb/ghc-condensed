{-# LANGUAGE CPP                 #-}
{-# LANGUAGE OverloadedStrings   #-}
import Control.Monad (fail, (>>=), (>>))
import Data.String (fromString)
import Prelude (fromInteger, fromRational, negate)
import Data.List (map, zip, (++))
import Data.Maybe (Maybe(Just, Nothing))
import Data.Either (Either(Left, Right), either)
import Data.Tuple (uncurry)
import Data.Bool (Bool(True))
import Data.Function (const, id, ($), (.))
import Data.Functor (Functor((<$)), (<$>))
import Control.Monad (Monad(return), mapM)
import Control.Applicative (Applicative((*>), (<*)))
import Data.Eq (Eq((/=), (==)))
import Data.Int (Int)
import Data.Semigroup (Semigroup((<>)))
import Data.Monoid (Monoid(mempty))
import Text.Show (Show(show))
import System.IO (FilePath, IO)
import Prelude (Num((+), (-)), error)
import Test.Tasty.Bench
import Data.Text (Text)
import Data.Functor.Identity  -- base >= 4.8
import Commonmark
import Commonmark.Extensions
import qualified Data.Text as T
import qualified Data.Text.IO as TIO

main :: IO ()
main = do
  sample <- T.replicate 10 <$> TIO.readFile "benchmark/sample.md"
  defaultMain
    [ benchCommonmark (smartPunctuationSpec <> defaultSyntaxSpec)
        ("commonmark +smart", sample)
    , benchCommonmark (autolinkSpec <> defaultSyntaxSpec)
        ("commonmark +autolink", sample)
    , benchCommonmark (attributesSpec <> defaultSyntaxSpec)
        ("commonmark +attributes", sample)
    , benchCommonmark (defaultSyntaxSpec <> pipeTableSpec)
        ("commonmark +pipe_table", sample)
    ]

benchCommonmark :: SyntaxSpec Identity (Html ()) (Html ())
                -> (String, Text)
                -> Benchmark
benchCommonmark spec (name, contents) =
  bench name $
    nf (either (error . show) renderHtml
        . runIdentity . parseCommonmarkWith spec . tokenize name)
    contents

