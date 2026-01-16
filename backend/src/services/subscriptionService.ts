import User from '../models/User';

export const handleWebhook = async (event: any) => {
    const firebaseUid = event.app_user_id;
    const user = await User.findOne({ firebaseUid });

    if (!user) {
        console.error(`User not found for webhook: ${firebaseUid}`);
        return; 
    }

    const eventTime = new Date(event.event_timestamp_ms);

    switch (event.type) {
        case 'INITIAL_PURCHASE':
        case 'RENEWAL':
            user.isPremium = true;
            user.subscriptionStats.lastRenewalDate = eventTime;
            
            // History güncelleme (Basitleştirilmiş)
            user.subscriptionHistory.push({
                status: 'active',
                startDate: eventTime,
                planId: event.product_id
            });
            break;

        case 'EXPIRATION':
            user.isPremium = false;
            // Son aktif kaydı bul ve kapat
            const lastActive = user.subscriptionHistory.reverse().find(h => h.status === 'active');
            if(lastActive) {
                lastActive.status = 'expired';
                lastActive.endDate = eventTime;
                
                // Gün sayısını istatistiğe ekle
                const diffTime = Math.abs(eventTime.getTime() - lastActive.startDate.getTime());
                const diffDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24)); 
                user.subscriptionStats.totalDaysSubscribed += diffDays;
            }
            break;
    }

    await user.save();
};