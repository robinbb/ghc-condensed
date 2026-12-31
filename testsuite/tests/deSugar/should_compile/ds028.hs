-- !!! ds028: failable pats in top row

module ShouldCompile where


import Prelude

-- when the first row of pats doesn't have convenient
-- variables to grab...

mAp _ []        = []
mAp f (x:xs)    = f x : mAp f xs

True  |||| _    =  True
False |||| x    =  x
