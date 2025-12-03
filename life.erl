-module(life).
-export([main/0]).

%% Conway's Game of Life on the terminal
%% Usage: erl -noshell -s life main -s init stop

main() ->
    Width  = 60,
    Height = 20,
    %% Classic "glider" starting pattern
    Initial = sets:from_list([{5,5},{6,6},{7},{7,5},{7,6},{7,7}]),
    run(Initial, Width, Height, 200).   % 200 ms between generations

run(World, W, H, Delay) ->
    print(World, W, H),
    timer:sleep(Delay),
    NewWorld = step(World, W, H),
    if NewWorld =/= World ->
            run(NewWorld, W, H, Delay);
       true ->
            io:format("~nStabilized or died after a few generations!~n")
    end.

step(World, W, H) ->
    AllCoords = [{X,Y} || X <- lists:seq(1,W), Y <- lists:seq(1,H)],
    lists:foldl(fun(Coord, Acc) ->
        case survives_or_born(Coord, World, W, H) of
            true  -> sets:add_element(Coord, Acc);
            false -> Acc
        end
    end, sets:new(), AllCoords).

survives_or_born({X,Y}=Cell, World, W, H) ->
    Neighbours = length([NB || DX <- [-1,0,1], DY <- [-1,0,1],
                               DX =/= 0 orelse DY =/= 0,
                               NB <- [{X+DX,Y+DY}],
                               in_bounds(NB, W, H),
                               sets:is_element(NB, World)]),
    Alive = sets:is_element(Cell, World),
    (Alive andalso (Neighbours =:= 2 orelse Neighbours =:= 3))
        orelse (not Alive andalso Neighbours =:= 3).

in_bounds({X,Y}, W, H) -> X >= 1 andalso X =< W andalso Y >= 1 andalso Y =< H.

print(World, W, H) ->
    io:format("\e[H\e[J"),   % clear screen (works in most terminals)
    lists:foreach(fun(Y) ->
        lists:foreach(fun(X) ->
            case sets:is_element({X,Y}, World) of
                true  -> io:format("#");
                false -> io:format(".")
            end
        end, lists:seq(1,W)),
        io:nl()
    end, lists:seq(1,H)),
    io:nl().
