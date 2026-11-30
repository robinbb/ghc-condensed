{-# LANGUAGE CPP #-}

import Control.Monad (fail)
import Control.Monad (guard)
import Prelude (fromInteger, fromRational, negate)
import Data.List (all, concatMap, foldr, lines, map, null, take)
import Data.Maybe (Maybe(Just, Nothing), maybe)
import Data.Either (Either(Left, Right))
import Data.Tuple (fst)
import Data.Bool (Bool(True), (&&))
import Data.Char (Char)
import Data.Function (const, flip, ($), (.))
import Data.Functor ((<$>))
import Control.Monad (Monad(return, (>>), (>>=)), (=<<))
import Data.Eq (Eq((/=), (==)))
import Data.Ord (Ord((<=), (>)))
import Data.Int (Int)
import Data.String (String)
import Data.Monoid (Monoid(mappend, mempty))
import Text.Show (Show(show))
import System.IO (IO)
import Prelude (Integer, Integral(mod), Num((+), (-)), even, odd)
import Control.Applicative
import Control.Monad.Logic
import Data.Semigroup (Semigroup (..))

parents :: [ (String, String) ]
parents = [ ("Sarah",  "John")
          , ("Arnold", "John")
          , ("John",   "Anne")
          ]

grandparent :: String -> Logic String
grandparent grandchild = do (p, c) <- choose parents
                            (c', g) <- choose parents
                            guard (c == c')
                            guard (g == grandchild)
                            pure p

choose = foldr ((<|>) . pure) empty

main = do let grandparents = observeAll (grandparent "Anne")
          putStrLn $ "Anne's grandparents are: " ++ show grandparents
