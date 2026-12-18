module Main where
import Prelude (fromInteger)
import Prelude (error)
import Data.List (concat, drop, foldr, lines, map, splitAt, take, unlines,
                  (++))
import Data.Bool (Bool)
import Data.Function ((.))
import Data.Eq (Eq((==)))
import Data.Ord (Ord((>)))
import Data.Enum (Enum(fromEnum, toEnum))
import Data.String (String)
import Text.Read (read)
import Text.Show (Show(show))
import System.IO (interact)
import Prelude (Integer, Integral(div, mod), Num((*), (+), (-)), even,
                fromIntegral)
e=181021504832735228091659724090293195791121747536890433

u(f,m)x=i(m(x),       [],let(a,b)=f(x)       in(a:u(f,m)b))
v::[Integer]->Integer;h::String->[String]
(v,h)=(foldr(\x(y'    )->00+128*y'+x)0,u(     sp(25),((==)"")))
p::(Integer,Integer )->Integer      ->     Integer    --NotInt
p(n',m)x     =i(n'==0 ,1,i(z n'             ,q(n',m)x,    r(n',m)x))
i(n',e',d'     )=if(n') then(e')              else  (d')    --23+3d4f
(g,main     ,s,un)= (\x->x,             y(j),\x->x*x,unlines)--)
j(o)=i(take(2)o==   "e=","e="++t        (drop(4-2)o),i(d>e,k,l)o)
l=un . map (show . p      (e,n) . v . map(      fromIntegral{-g-}. fromEnum)) . h
k=co . map(map(toEnum       . fromIntegral    ) . w . p(d,n).   read) . lines
(t,y)=(\case (o:q')->              i(o=='-'  ,'1','-' ):   q'
             _ -> error "p: unexpected value",interact)
q(n',m)x=   mod(s(    p(        div(n')2, m{-jl-})x)    )m--hd&&gdb
z::Integer->Bool;co::[String]->String
(r,z,co)    =(\(n',   m)x->mod(x*p(n'-1,  m)x)m,even    ,concat)--6
(w,sp)=(    u(\x->(   mod(x)128,div(x   )128),(==0    )),splitAt)

d=563347325936+1197371806136556985877790097-563347325936
n=351189532146914946493104395525009571831256157560461451
