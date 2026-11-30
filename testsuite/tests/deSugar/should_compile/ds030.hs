-- !!! ds030: checks that types substituted into binders
--
module ShouldCompile where

import Prelude (fromInteger)

import Data.Int (Int)

f x = case x of [] -> (3::Int) ; _ -> (4::Int)
