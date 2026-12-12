-- Test purpose:
-- Break properly if MonadFail is live

module MonadFailWarnings where

import Data.Eq ((==))
import Control.Monad (fail, (>>=), (>>))
import Prelude (fromInteger, fromRational, negate)

import Data.Maybe (Maybe(Just))
import Data.Functor (Functor(fmap))
import Control.Monad (Monad((>>=)))
import Control.Applicative (Applicative(pure, (<*>)))
import System.IO (IO)
import Prelude (undefined)

import Control.Monad.Fail
import Control.Monad.ST
import Data.Functor.Identity



general :: Monad m => m a
general = do
    Just _x <- undefined
    undefined



general' :: MonadFail m => m a
general' = do
    Just _x <- undefined
    undefined



identity :: Identity a
identity = do
    Just _x <- undefined
    undefined



io :: IO a
io = do
    Just _x <- undefined
    undefined



reader :: r -> a
reader = do
    Just _x <- undefined
    undefined



newtype Newtype a = Newtype a
newtypeMatch :: Identity a
newtypeMatch = do
    Newtype _x <- undefined
    undefined



data Data a = Data a
singleConMatch :: Identity a
singleConMatch = do
    Data _x <- undefined
    undefined



data Maybe' a = Nothing' | Just' a
instance Functor Maybe' where fmap = undefined
instance Applicative Maybe' where pure = undefined; (<*>) = undefined
instance Monad Maybe' where (>>=) = undefined
instance MonadFail Maybe' where fail = undefined
customFailable :: Maybe' a
customFailable = do
    Just _x <- undefined
    undefined


wildcardx, explicitlyIrrefutable, wildcard_, tuple :: Monad m => m a
wildcardx = do
    _x <- undefined
    undefined
explicitlyIrrefutable = do
    ~(_x:_) <- undefined
    undefined
wildcard_ = do
    _ <- undefined
    undefined
tuple = do
    (_a,_) <- undefined
    undefined
