{-# LANGUAGE CPP #-}
{-# LANGUAGE Safe #-}

module Protolude.Functor (
  Functor(fmap),
  ($>),
  (<$),
  (<$>),
  (<<$>>),
  (<&>),
  void,
  foreach,
) where

import Data.Functor (Functor(fmap, (<$)), (<$>))

import Data.Function ((.), flip)
import Data.Functor ((<&>))

import Data.Functor (
    ($>)
  , void
  )

infixl 4 <<$>>

(<<$>>) :: (Functor f, Functor g) => (a -> b) -> f (g a) -> f (g b)
(<<$>>) = fmap . fmap

foreach :: Functor f => f a -> (a -> b) -> f b
foreach = flip fmap

