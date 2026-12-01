module Protolude.Partial
  ( head,
    init,
    tail,
    last,
    foldl,
    foldr,
    foldl',
    foldr',
    foldr1,
    foldl1,
    cycle,
    maximum,
    minimum,
    (!!),
    sum,
    product,
    fromJust,
    read,
  )
where

import Data.List (foldl, foldl', foldl1, foldr, foldr1, product, sum)

import Data.Foldable (foldr')
import Data.List ((!!), cycle, head, init, last, maximum, minimum, tail)
import Data.Maybe (fromJust)
import Text.Read (read)
