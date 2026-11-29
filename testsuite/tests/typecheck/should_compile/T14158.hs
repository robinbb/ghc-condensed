{-# LANGUAGE TypeApplications #-}

module T14158 where

import Control.Monad (Monad((>>=)))

import qualified Control.Category as Cat

foo = (Cat.id @(->) >>=)
