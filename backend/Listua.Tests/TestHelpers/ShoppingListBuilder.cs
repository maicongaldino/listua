using Listua.Domain.Entities;
using Listua.Domain.ValueObjects;

namespace Listua.Tests.TestHelpers;

public static class ShoppingListBuilder
{
    public static ShoppingList CreateWithItems()
    {
        var list = new ShoppingList("Compras da Semana", "Mercado", Money.Create(450m), "Maicon");
        list.AddItem("Café em grãos", Quantity.Create(1, "pct"), "Torra média", Money.Create(38.90m));
        list.AddItem("Leite integral", Quantity.Create(3, "un"), null, Money.Create(5.90m));
        return list;
    }
}
