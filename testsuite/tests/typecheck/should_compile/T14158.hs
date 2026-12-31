{-# LANGUAGE TypeApplications #-}

module T14158 where

import Prelude

import qualified Control.Category as Cat

foo = (Cat.id @(->) >>=)
