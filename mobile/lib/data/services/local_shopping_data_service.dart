import 'package:flutter/material.dart';
import '../../domain/models/shopping_models.dart';

/// Service stateless que fornece dados locais iniciais (substituível por ApiClient + SupabaseService).
class LocalShoppingDataService {
  const LocalShoppingDataService();

  List<ShoppingList> getInitialLists() => const [
        ShoppingList(
          id: 'list-semana',
          title: 'Compras da Semana',
          category: 'Mercado',
          icon: Icons.shopping_basket_rounded,
          shareCode: 'LST-8A4F2C',
          budget: 450.0,
          recentActivity: 'Ana marcou Leite integral há 2 min',
          collaborators: [
            Collaborator(name: 'Maicon', initials: 'MG', isShoppingNow: true),
            Collaborator(name: 'Ana', initials: 'AN', isShoppingNow: true),
            Collaborator(name: 'Lucas', initials: 'LC', isShoppingNow: false),
          ],
          items: [
            ShoppingItem(
              id: 'i1',
              name: 'Café em grãos especial',
              quantity: 1,
              unit: 'pct',
              notes: 'Torra média 500g',
              estimatedPrice: 38.90,
              icon: Icons.coffee_rounded,
              isPurchased: true,
              purchasedBy: 'Maicon',
            ),
            ShoppingItem(
              id: 'i2',
              name: 'Leite integral',
              quantity: 3,
              unit: 'un',
              estimatedPrice: 5.90,
              icon: Icons.local_drink_rounded,
              isPurchased: true,
              purchasedBy: 'Ana',
            ),
            ShoppingItem(
              id: 'i3',
              name: 'Abacate Hass',
              quantity: 2,
              unit: 'un',
              notes: 'Escolher mais firmes',
              estimatedPrice: 7.00,
              icon: Icons.eco_rounded,
            ),
            ShoppingItem(
              id: 'i4',
              name: 'Azeite extravirgem',
              quantity: 1,
              unit: 'un',
              notes: '500ml vidro escuro',
              estimatedPrice: 42.50,
              icon: Icons.water_drop_rounded,
            ),
            ShoppingItem(
              id: 'i5',
              name: 'Pão de fermentação natural',
              quantity: 1,
              unit: 'un',
              estimatedPrice: 18.00,
              icon: Icons.bakery_dining_rounded,
            ),
          ],
        ),
        ShoppingList(
          id: 'list-churrasco',
          title: 'Churrasco de Domingo',
          category: 'Evento',
          icon: Icons.outdoor_grill_rounded,
          shareCode: 'LST-9B2E11',
          budget: 320.0,
          isPlanned: true,
          recentActivity: 'Planejada para domingo',
          collaborators: [
            Collaborator(name: 'Maicon', initials: 'MG', isShoppingNow: false),
            Collaborator(name: 'Ana', initials: 'AN', isShoppingNow: false),
          ],
          items: [
            ShoppingItem(
              id: 'c1',
              name: 'Picanha fatiada',
              quantity: 1.5,
              unit: 'kg',
              estimatedPrice: 79.90,
              icon: Icons.restaurant_rounded,
            ),
            ShoppingItem(
              id: 'c2',
              name: 'Carvão vegetal',
              quantity: 1,
              unit: 'sc',
              estimatedPrice: 28.00,
              icon: Icons.local_fire_department_rounded,
            ),
          ],
        ),
        ShoppingList(
          id: 'list-farmacia',
          title: 'Farmácia & Casa',
          category: 'Cuidados',
          icon: Icons.medical_services_rounded,
          shareCode: 'LST-3C7D90',
          isPlanned: true,
          recentActivity: 'Atualizada ontem',
          collaborators: [
            Collaborator(name: 'Maicon', initials: 'MG', isShoppingNow: false),
          ],
          items: [
            ShoppingItem(
              id: 'f1',
              name: 'Protetor solar FPS 50',
              quantity: 1,
              unit: 'un',
              estimatedPrice: 64.90,
              icon: Icons.wb_sunny_rounded,
            ),
          ],
        ),
      ];

  List<ProductSuggestion> getSuggestions() => const [
        ProductSuggestion(name: 'Ovos caipira', unit: 'dz', estimatedPrice: 16.50, icon: Icons.egg_rounded),
        ProductSuggestion(name: 'Banana prata', unit: 'kg', estimatedPrice: 8.90, icon: Icons.eco_rounded),
        ProductSuggestion(name: 'Queijo minas', unit: 'un', estimatedPrice: 22.00, icon: Icons.lunch_dining_rounded),
        ProductSuggestion(name: 'Detergente neutro', unit: 'un', estimatedPrice: 3.50, icon: Icons.cleaning_services_rounded),
      ];

  List<HistoryEntry> getHistory() => const [
        HistoryEntry(
          id: 'h1',
          title: 'Mercado do Mês',
          dateLabel: '18 dez 2026',
          totalSpent: 418.40,
          itemsCount: 18,
          items: [
            ShoppingItem(id: 'hi1', name: 'Arroz integral', quantity: 2, unit: 'kg', estimatedPrice: 12.90),
            ShoppingItem(id: 'hi2', name: 'Feijão carioca', quantity: 2, unit: 'kg', estimatedPrice: 9.50),
            ShoppingItem(id: 'hi3', name: 'Café em grãos', quantity: 1, unit: 'pct', estimatedPrice: 38.90),
          ],
        ),
        HistoryEntry(
          id: 'h2',
          title: 'Feira Orgânica',
          dateLabel: '11 dez 2026',
          totalSpent: 126.00,
          itemsCount: 9,
          items: [
            ShoppingItem(id: 'hi4', name: 'Tomate cereja', quantity: 2, unit: 'cx', estimatedPrice: 8.50),
            ShoppingItem(id: 'hi5', name: 'Alface americana', quantity: 2, unit: 'un', estimatedPrice: 5.00),
          ],
        ),
      ];
}
